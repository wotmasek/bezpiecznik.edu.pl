"""Measure offline address-index and routing-graph sizes for an OSM PBF extract.

Stages (each should be run as its own process so the peak RAM is per stage):

  PBF=/home/weak/development/data/poland-latest.osm.pbf
  WORK=/home/weak/Dokumenty/bezpiecznik/Bz-next/research/handoff-next/map/work
  S=/home/weak/Dokumenty/bezpiecznik/Bz-next/tools/measure_poland_offline.py
  U="/home/weak/.local/bin/uv run --with osmium --with numpy --with scipy --with zstandard python"
  /usr/bin/time -v $U $S extract $PBF $WORK   # one pyosmium pass -> stage.db + ways.npz
  /usr/bin/time -v $U $S index   $WORK         # final SQLite + FTS5, compression
  /usr/bin/time -v $U $S graph   $WORK         # foot / car / combined graph sizes

Each stage prints a JSON line with its metrics (wall seconds, peak RSS MB).
Simplifications (all deliberate, listed in the report): addresses come from
nodes and ways only (no multipolygon relations); the city of an address without
addr:city and of every street is the nearest place node; "per municipality"
street dedup uses (name, 0.1 deg grid cell) because no boundaries are loaded.
"""
import json, os, resource, sqlite3, sys, time

import numpy as np

PLACES = {"city", "town", "village", "hamlet", "suburb"}
CAR = {"motorway", "trunk", "primary", "secondary", "tertiary", "unclassified", "residential",
       "service", "living_street", "motorway_link", "trunk_link", "primary_link",
       "secondary_link", "tertiary_link", "road"}
FOOT = {"footway", "path", "pedestrian", "steps", "residential", "service", "track", "living_street",
        "unclassified", "tertiary", "secondary", "primary", "trunk", "tertiary_link",
        "secondary_link", "primary_link", "trunk_link", "road", "cycleway", "corridor", "bridleway"}
# class ids for the flags byte (bits 0-4), bit5 oneway, bit6 foot, bit7 car
CLS = {h: i for i, h in enumerate(sorted(CAR | FOOT))}


def rss_mb():
    return resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1024


def report(stage, t0, **kw):
    print(json.dumps(dict(stage=stage, wall_s=round(time.time() - t0, 1), peak_rss_mb=round(rss_mb()), **kw)))


# ------------------------------------------------------------------ extract
def extract(pbf, work):
    import osmium
    from array import array

    db = os.path.join(work, "stage.db")
    if os.path.exists(db):
        os.remove(db)
    con = sqlite3.connect(db)
    con.execute("create table raw(kind int, name text, hn text, city text, pc text, lat int, lon int)")
    buf = []

    def put(*r):
        buf.append(r)
        if len(buf) >= 200000:
            flush()

    def flush():
        con.executemany("insert into raw values(?,?,?,?,?,?,?)", buf)
        buf.clear()

    # routing: flat per-way node arrays
    nid, nlat, nlon = array("q"), array("i"), array("i")
    wlen, wflag = array("I"), array("B")
    cnt = dict(addr_nodes=0, addr_ways=0, places=0, streets_ways=0, routable_ways=0)

    def car_ok(t, hw):
        if hw not in CAR:
            return False
        if t.get("motor_vehicle") in ("no", "private") or t.get("vehicle") in ("no", "private"):
            return False
        a = t.get("access")
        if a in ("no", "private") and t.get("motor_vehicle") not in ("yes", "designated", "permissive", "destination"):
            return False
        return True

    def foot_ok(t, hw):
        if hw not in FOOT:
            return False
        if hw in ("cycleway", "bridleway") and t.get("foot") not in ("yes", "designated", "permissive"):
            return False
        if t.get("foot") in ("no", "private"):
            return False
        if t.get("access") in ("no", "private") and t.get("foot") not in ("yes", "designated", "permissive"):
            return False
        return True

    class H(osmium.SimpleHandler):
        def node(self, n):
            t = n.tags
            hn = t.get("addr:housenumber")
            if hn:
                cnt["addr_nodes"] += 1
                put(0, t.get("addr:street") or t.get("addr:place") or "", hn,
                    t.get("addr:city") or t.get("addr:place") or "", t.get("addr:postcode") or "",
                    n.location.y // 10, n.location.x // 10)
            else:
                p = t.get("place")
                if p in PLACES and t.get("name"):
                    cnt["places"] += 1
                    put(1, t.get("name"), "", p, "", n.location.y // 10, n.location.x // 10)

        def way(self, w):
            t = w.tags
            hn = t.get("addr:housenumber")
            if hn:
                try:
                    xs = [(r.location.x, r.location.y) for r in w.nodes]
                except osmium.InvalidLocationError:
                    xs = []
                if xs:
                    cnt["addr_ways"] += 1
                    put(0, t.get("addr:street") or t.get("addr:place") or "", hn,
                        t.get("addr:city") or t.get("addr:place") or "", t.get("addr:postcode") or "",
                        sum(y for _, y in xs) // len(xs) // 10, sum(x for x, _ in xs) // len(xs) // 10)
            hw = t.get("highway")
            if not hw or t.get("area") == "yes":
                return
            if hw in CAR and t.get("name") and car_ok(t, hw):
                cnt["streets_ways"] += 1
                try:
                    r = w.nodes[len(w.nodes) // 2]
                    put(2, t.get("name"), "", "", "", r.location.y // 10, r.location.x // 10)
                except osmium.InvalidLocationError:
                    pass
            c, f = car_ok(t, hw), foot_ok(t, hw)
            if not (c or f) or len(w.nodes) < 2:
                return
            try:
                pts = [(r.ref, r.location.y // 10, r.location.x // 10) for r in w.nodes]
            except osmium.InvalidLocationError:
                return
            ow = t.get("oneway")
            one = 0
            if c and (ow in ("yes", "1", "true") or t.get("junction") in ("roundabout", "circular")
                      or hw in ("motorway", "motorway_link") and ow != "no"):
                one = 1
            elif c and ow == "-1":
                one = 1
                pts.reverse()
            cnt["routable_ways"] += 1
            wflag.append(CLS[hw] | one << 5 | f << 6 | c << 7)
            wlen.append(len(pts))
            nid.extend(p[0] for p in pts)
            nlat.extend(p[1] for p in pts)
            nlon.extend(p[2] for p in pts)

    t0 = time.time()
    H().apply_file(pbf, locations=True, idx="sparse_mem_array")
    flush()
    con.commit()
    con.close()
    np.savez(os.path.join(work, "ways.npz"), nid=np.frombuffer(nid, "i8"), lat=np.frombuffer(nlat, "i4"),
             lon=np.frombuffer(nlon, "i4"), wlen=np.frombuffer(wlen, "u4"), wflag=np.frombuffer(wflag, "u1"))
    report("extract", t0, **cnt, way_node_refs=len(nid), stage_db_mb=round(os.path.getsize(db) / 2**20))


# ------------------------------------------------------------------ index
def index(work):
    from scipy.spatial import cKDTree
    import zstandard

    t0 = time.time()
    src = sqlite3.connect(os.path.join(work, "stage.db"))
    out = os.path.join(work, "poland_addr.sqlite")
    if os.path.exists(out):
        os.remove(out)

    def arr(kind):
        return src.execute("select name,hn,city,pc,lat,lon from raw where kind=?", (kind,)).fetchall()

    places = arr(1)
    pxy = np.array([(p[4] / 1e6 * 1.0, p[5] / 1e6 * np.cos(np.radians(52))) for p in places])
    tree = cKDTree(pxy)
    pname = [p[0] for p in places]

    def nearest(rows):
        q = np.array([(r[4] / 1e6, r[5] / 1e6 * np.cos(np.radians(52))) for r in rows])
        return tree.query(q, workers=-1)[1] if len(rows) else []

    # streets: one per (name, 0.1deg cell)
    seen, streets = set(), []
    for n, _, _, _, la, lo in arr(2):
        k = (n, la // 100000, lo // 100000)
        if k not in seen:
            seen.add(k)
            streets.append((n, "", "", "", la, lo))
    st_city = nearest(streets)
    addrs = arr(0)
    need = [i for i, r in enumerate(addrs) if not r[2]]
    near = nearest([addrs[i] for i in need])
    fill = dict(zip(need, near))

    con = sqlite3.connect(out)
    con.executescript("""pragma journal_mode=off; pragma synchronous=off;
      create table addr(id integer primary key, name text, hn text, city text, pc text, lat_e6 int, lon_e6 int);""")

    def rows():
        i = 0
        for j, r in enumerate(addrs):
            yield (i, r[0], r[1], r[2] or pname[fill[j]], r[3], r[4], r[5]); i += 1
        for r, c in zip(streets, st_city):
            yield (i, r[0], "", pname[c], "", r[4], r[5]); i += 1
        for r in places:
            yield (i, r[0], "", r[0], "", r[4], r[5]); i += 1

    con.executemany("insert into addr values(?,?,?,?,?,?,?)", rows())
    con.commit()
    t1 = time.time()
    base_mb = os.path.getsize(out) / 2**20
    con.execute("""create virtual table addr_fts using fts5(name, hn, city, pc, content='addr', content_rowid='id',
                   tokenize='unicode61 remove_diacritics 2')""")
    con.execute("insert into addr_fts(addr_fts) values('rebuild')")
    con.commit()
    t2 = time.time()
    n = con.execute("select count(*) from addr").fetchone()[0]
    con.execute("vacuum")
    con.close()
    size = os.path.getsize(out)
    zst_t = time.time()
    z = len(zstandard.ZstdCompressor(level=19, threads=-1).compress(open(out, "rb").read()))
    zst_t = time.time() - zst_t
    report("index", t0, rows_total=n, rows_addresses=len(addrs), rows_streets=len(streets), rows_places=len(places),
           sqlite_mb=round(size / 2**20, 1), table_only_mb=round(base_mb, 1), table_build_s=round(t1 - t0, 1),
           fts_build_s=round(t2 - t1, 1), zstd19_mb=round(z / 2**20, 1), zstd19_s=round(zst_t, 1))


# ------------------------------------------------------------------ graph
def hav(lat1, lon1, lat2, lon2):
    """metres, inputs int e6 degrees (arrays)"""
    p = np.pi / 180e6
    a = np.sin((lat2 - lat1) * p / 2) ** 2 + np.cos(lat1 * p) * np.cos(lat2 * p) * np.sin((lon2 - lon1) * p / 2) ** 2
    return 12742000 * np.arcsin(np.sqrt(a))


def build(name, nid, lat, lon, wlen, wflag, mask):
    """mask: per-way bool. Returns metrics + compressed sizes."""
    import zstandard, gzip

    t0 = time.time()
    wid = np.repeat(np.arange(len(wlen)), wlen)
    keep = mask[wid]
    nid, lat, lon, wid = nid[keep], lat[keep], lon[keep], wid[keep]
    wl = wlen[mask].astype(np.int64)
    wf = wflag[mask]
    wid = np.repeat(np.arange(len(wl)), wl)
    n = len(nid)
    # vertex = way endpoint, or node referenced more than once in the set
    u, inv, c = np.unique(nid, return_inverse=True, return_counts=True)
    start = np.cumsum(wl) - wl
    end = start + wl - 1
    isv = c[inv] >= 2
    isv[start] = True
    isv[end] = True
    pos = np.flatnonzero(isv)
    same = wid[pos[1:]] == wid[pos[:-1]]
    a, b = pos[:-1][same], pos[1:][same]
    seg = np.zeros(n)
    seg[:-1] = hav(lat[:-1], lon[:-1], lat[1:], lon[1:])
    cum = np.concatenate([[0], np.cumsum(seg)])
    length = np.rint(cum[b] - cum[a]).astype(np.int64)
    nshape = b - a - 1
    vid_node = inv[pos]                     # unique-node index of every vertex position
    vu, vidx = np.unique(vid_node, return_inverse=True)
    vmap = np.empty(len(pos), np.int64)
    vmap[:] = vidx
    efrom, eto = vmap[np.searchsorted(pos, a)], vmap[np.searchsorted(pos, b)]
    nv, ne, ns = len(vu), len(a), int(nshape.sum())
    # vertex coords: first position of each unique vertex node
    vlat = np.empty(nv, np.int32); vlon = np.empty(nv, np.int32)
    vlat[vmap] = lat[pos]; vlon[vmap] = lon[pos]
    flags = wf[wid[a]]
    # --- binary layouts
    verts = np.stack([vlat, vlon], 1).astype("<i4").tobytes()
    edges32 = (np.stack([efrom, eto], 1).astype("<i4").tobytes() + length.astype("<u4").tobytes() + flags.tobytes())
    edges16 = (np.stack([efrom, eto], 1).astype("<i4").tobytes() + np.minimum(length, 65535).astype("<u2").tobytes()
               + flags.tobytes())
    # shapes: delta-encoded int16 pairs along each edge (first delta from the from-vertex) + 1 byte count per edge
    inner = np.ones(n, bool); inner[pos] = False
    ilat, ilon = lat[inner].astype(np.int64), lon[inner].astype(np.int64)
    prev_lat, prev_lon = np.roll(lat, 1).astype(np.int64)[inner], np.roll(lon, 1).astype(np.int64)[inner]
    dlat, dlon = ilat - prev_lat, ilon - prev_lon
    over16 = int((np.abs(dlat) > 32767).sum() + (np.abs(dlon) > 32767).sum())
    shapes = np.stack([np.clip(dlat, -32768, 32767), np.clip(dlon, -32768, 32767)], 1).astype("<i2").tobytes()
    counts = np.minimum(nshape, 255).astype("u1").tobytes()
    zc = zstandard.ZstdCompressor(level=19, threads=-1)
    mb = lambda x: round(x / 2**20, 1)
    raw_no = len(verts) + len(edges32)
    raw_sh = raw_no + len(shapes) + len(counts)
    blob_no = verts + edges32
    blob_sh = blob_no + counts + shapes
    res = dict(set=name, ways=int(len(wl)), vertices=nv, edges=ne, shape_points=ns,
               edges_len_gt_65535m=int((length > 65535).sum()), shape_deltas_over_int16=over16,
               edges_gt_255_shape_pts=int((nshape > 255).sum()), total_km=round(float(length.sum()) / 1000),
               mb_no_shapes_u32len=mb(raw_no), mb_no_shapes_u16len=mb(len(verts) + len(edges16)),
               mb_with_shapes_u32len=mb(raw_sh), shapes_only_mb=mb(len(shapes) + len(counts)),
               zstd19_mb_no_shapes=mb(len(zc.compress(blob_no))), zstd19_mb_with_shapes=mb(len(zc.compress(blob_sh))),
               gzip9_mb_with_shapes=mb(len(gzip.compress(blob_sh, 9))), build_s=round(time.time() - t0, 1))
    print(json.dumps(res), flush=True)
    return res


def graph(work):
    t0 = time.time()
    z = np.load(os.path.join(work, "ways.npz"))
    nid, lat, lon, wlen, wflag = z["nid"], z["lat"], z["lon"], z["wlen"], z["wflag"]
    out = {}
    for name, m in (("foot", (wflag >> 6 & 1) == 1), ("car", (wflag >> 7 & 1) == 1), ("combined", wflag >= 64)):
        out[name] = build(name, nid, lat, lon, wlen, wflag, m)
    report("graph", t0)


if __name__ == "__main__":
    s = sys.argv[1]
    {"extract": lambda: extract(sys.argv[2], sys.argv[3]), "index": lambda: index(sys.argv[2]),
     "graph": lambda: graph(sys.argv[2])}[s]()
