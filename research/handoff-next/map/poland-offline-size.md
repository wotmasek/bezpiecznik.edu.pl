# Poland offline data sizes: address search + routing graph

Date: 2026-11-30. Input: `poland-latest.osm.pbf` (2.1 GB). Machine: 24 cores, 125 GB RAM, single-threaded Python (pyosmium 4.3.2, numpy, scipy, zstandard; SQLite 3.53.1). Raw output: `poland-offline-run.log`. Script: `tools/measure_poland_offline.py`. All sizes in MiB (2^20).

## Commands

```
PBF=/home/weak/development/data/poland-latest.osm.pbf
WORK=/home/weak/Dokumenty/bezpiecznik/Bz-next/research/handoff-next/map/work
S=/home/weak/Dokumenty/bezpiecznik/Bz-next/tools/measure_poland_offline.py
U="/home/weak/.local/bin/uv run --with osmium --with numpy --with scipy --with zstandard python"
$U $S extract $PBF $WORK   # 1 pyosmium pass: addresses/places/streets -> stage.db, routable ways -> ways.npz
$U $S index   $WORK        # final SQLite + FTS5 + zstd -19
$U $S graph   $WORK        # foot / car / combined graph
```
Each stage is a separate process, so peak RSS is per stage.

## 1. Address / place search index (SQLite + FTS5)

Schema: `addr(id, name, hn, city, pc, lat_e6, lon_e6)` + external-content `addr_fts(name, hn, city, pc)` with `unicode61 remove_diacritics 2`.

| Item | Value |
|---|---|
| Address rows (housenumber nodes 3,206,573 + ways 5,402,558; 8,609,131 after merge) | 8,609,131 |
| Street rows (791,238 named car-routable ways -> 263,377 unique name + 0.1 deg cell) | 263,377 |
| Place rows (city/town/village/hamlet/suburb) | 107,280 |
| **Total rows** | **8,979,788** |
| SQLite, table only (no FTS) | 439 MiB |
| **SQLite with FTS5** | **766 MiB** (803,008,512 B) |
| zstd -19 (download size) | **168.6 MiB** |

| Step | Wall | Peak RSS |
|---|---|---|
| extract (PBF pass, incl. routing arrays) | 385 s | 4.7 GB |
| index: table build | 18 s | 7.4 GB |
| index: FTS5 rebuild | 17 s | (same process) |
| index: total incl. KD-tree, vacuum, zstd -19 (22.8 s) | 60 s | 7.4 GB |

Kept: `work/poland_addr.sqlite` (766 MiB, under the 1.5 GB limit).

## 2. Routing graph

Vertices = way endpoints + nodes shared by 2+ way positions within the set. Layout: vertices int32 lat/lon pairs (8 B); edges from int32, to int32, length (uint32 = 4 B, or uint16 = 2 B), flags uint8 (class 5 bits, oneway, foot, car); shapes = int16 delta pairs (4 B/point) plus 1 B per edge count. Compression runs on the concatenated buffer.

| Set | Ways | Vertices | Edges | Shape pts | Total km |
|---|---|---|---|---|---|
| FOOT | 6,058,820 | 9,786,706 | 12,577,460 | 27,445,308 | 1,293,048 |
| CAR | 2,934,807 | 4,419,921 | 4,983,823 | 13,020,197 | 586,458 |
| COMBINED (foot or car) | 6,108,660 | 9,829,304 | 12,644,785 | 27,687,783 | 1,307,615 |

| Set | No shapes, u32 len | No shapes, u16 len | With shapes (u32 len) | Shapes alone | zstd -19 no shapes | zstd -19 with shapes | gzip -9 with shapes |
|---|---|---|---|---|---|---|---|
| FOOT | 230.6 | 206.6 | 347.3 | 116.7 | 110.0 | 189.0 | 202.3 |
| CAR | 95.5 | 86.0 | 149.9 | 54.4 | 49.6 | 86.7 | 92.5 |
| COMBINED | 231.8 | 207.6 | 349.4 | 117.7 | 110.7 | 189.8 | 203.8 |

Notes: no edge exceeded 65,535 m (u16 length is safe; max edge here < 65 km). Only 5 / 4 / 7 shape deltas exceeded int16 (FOOT / CAR / COMBINED) and 41 / 3 / 41 edges had more than 255 shape points: negligible, handled by splitting an edge. The combined graph is only about 1.5 percent larger than FOOT alone because the CAR network is almost a subset of the walkable one; a single combined graph with per-edge foot/car flags is much cheaper than two graphs (350 vs 347 + 150 MiB).

| Step | Wall | Peak RSS |
|---|---|---|
| extract (shared with part 1, ways.npz = 46,441,228 node refs, 774 MB) | 385 s | 4.7 GB |
| graph build FOOT | 105 s | |
| graph build CAR | 51 s | |
| graph build COMBINED | 104 s | |
| graph stage total (loading + 3 builds + compression) | 261 s | 9.6 GB |

## Summary against the 5-10 GB budget

Search index 0.17 GB compressed (0.77 GB installed) + combined routing graph with shapes 0.19 GB compressed (0.35 GB installed) = about 0.4 GB on disk after unpacking about 1.1 GB. Both fit comfortably.

## Not measured / caveats

- GraphHopper reference import: skipped (optional; not run). The sizes above are for our own minimal format and exclude everything a production engine adds (turn restrictions, speed/surface attributes, spatial index for snapping, contraction hierarchies/landmarks for fast queries). Expect a real engine's graph to be several times larger.
- No routing query speed, no spatial index (snapping to nearest edge), no turn restrictions, no street names or instructions on edges (names would add a string table).
- Addresses only from nodes and ways. Multipolygon-relation buildings with addr tags are not included; way centroid = mean of nodes.
- City: addr:city (or addr:place) if present, else nearest place node (not a point-in-boundary lookup; may be wrong near borders). No municipality boundaries loaded; "one street per municipality" approximated by name + 0.1 degree grid cell (about 7 x 11 km).
- Postcode only when tagged on the object (no postcode filling).
- The FTS index indexes housenumbers and postcodes as tokens as well; a leaner FTS (name + city only) or normalized city/street tables would be smaller: not measured.
- Street entries only for car-routable named highways (not named footways/paths).
- Access handling is rough: access/motor_vehicle/foot no|private excluded unless overridden; no conditional restrictions; `service` (parking aisles, driveways) kept in CAR; `track` in FOOT (large share of FOOT km); cycleway/bridleway only with foot=yes/designated/permissive. Vertex set is computed per graph set (no merging of degree-2 vertices after oneway splitting).
- Wall times are single runs on a machine under other load; peak RSS is ru_maxrss of the process (Python lists inflate the index stage, not representative of a tuned pipeline).
- Intermediates (`stage.db`, `ways.npz`) were deleted; only `work/poland_addr.sqlite` remains.
