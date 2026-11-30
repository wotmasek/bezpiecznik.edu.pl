# Trasa piesza z prowadzeniem

**Priorytet:** P0 (ranking #12) · **Obszar:** Mapa · **Status:** zbadane · **Offline:** tak
**Opis w specyfikacji:** [Trasy](../02-funkcje/03-mapa/trasy.md) · **Źródło pomysłu:** ranking, zakres MVP („pierwsza w kolejce”), rozmowa z 2026-11-30

## Po co

Kierunek w linii prostej nie wystarcza w mieście: rzeka, tory albo ogrodzony teren wydłużają drogę kilka razy. Użytkownik ma dostać drogę po chodnikach i ulicach do schronu, szpitala, AED albo domu, bez internetu.

## Stan dziś

Sprawdzone 2026-11-30, gałąź `auto/next`:

- Jest prowadzenie w linii prostej: linia do celu, odległość, czas i [kompas](../02-funkcje/03-mapa/kompas.md) (`app/lib/mapa/map_screen.dart`, karta „Droga do domu” w `app/lib/czat/templates/map/home_card.dart`).
- Grafu dróg ani silnika tras nie ma.
- Pomiar danych dla całej Polski: `research/handoff-next/map/poland-offline-size.md` (skrypt `tools/measure_poland_offline.py`).

## Zakres

- Graf pieszy z OSM w jednym pliku z grafem samochodowym (flagi pieszo/samochód na krawędzi), budowany jedną komendą z PBF.
- Własny silnik w Dart: A\* (albo dwukierunkowy Dijkstra) na grafie czytanym z pliku mapowanego w pamięci, bez ładowania całości do RAM.
- Dociąganie pozycji do najbliższej krawędzi (indeks przestrzenny).
- Nazwy ulic na krawędziach (tablica napisów), z nich instrukcje: „Za 120 m skręć w lewo w Jagiellońską”.
- Prowadzenie: linia trasy, następny skręt, odległość do celu, przeliczenie trasy po zejściu z niej o ok. 30 m.
- Start bez GPS z pozycji wpisanej ręcznie: [Gdzie jestem bez GPS](gdzie-jestem-bez-gps.md).
- Bez fixu GPS: przejście na kompas z ostatnią znaną pozycją (jak w specyfikacji).
- Poza zakresem: prowadzenie głosem, schody i windy, utrudnienia na bieżąco.

## Dane i zależności

- Dane: OpenStreetMap (ODbL), ta sama licencja co punkty i kafelki. Podpis „© OpenStreetMap contributors” już jest na mapie.
- Rozmiar zmierzony dla całej Polski (własny minimalny format, graf pieszy i samochodowy razem, z kształtami): **190 MiB do pobrania, 350 MiB po instalacji**, 9,83 mln wierzchołków, 12,64 mln krawędzi. Bez nazw ulic, indeksu do dociągania i zakazów skrętu.
- Zachodniopomorskie: szacunek ok. 10–20 MiB (PBF regionu to ok. 5% PBF Polski). Niezmierzone.
- Zależy od: [paczek regionów](paczki-regionow.md) (dla zasięgu poza regionem), [mapy Polski](mapa-polski.md).
- Biblioteki gotowe odrzucone: GraphHopper (Apache-2.0) nie wspiera już oficjalnie Androida offline; silnik C++/Java łamie zasadę „bez pluginów tylko na Androida”.

## Ryzyka i otwarte pytania

- **Zasięg na start** (decyzja właściciela): zachodniopomorskie czy cała Polska. Rekomendacja: region, potem paczki województw.
- RAM: model czatu zajmuje ok. 1,7 GB na telefonie z 6 GB. Graf tylko przez mmap, trasy liczone tylko na ekranie mapy.
- Jakość danych OSM w terenie wiejskim (ścieżki `track`, brak chodników). Pokazywać źródło danych.
- Wydajność A\* w Dart na długich trasach. Trasy piesze są krótkie, ale trzeba zmierzyć.

## Gotowe, gdy

- Wzorzec: GraphHopper postawiony na komputerze na tym samym PBF. Na ~200 losowych parach punktów w regionie długość naszej trasy różni się od wzorca o ≤ 5% w 95% przypadków.
- Mi 9T Pro: czas wyliczenia trasy 1 / 5 / 20 km, p50 i p90, oraz dodatkowy RAM w raporcie. Cel do ustalenia po pierwszym pomiarze (propozycja: p90 < 1 s dla 5 km).
- Czat: „zaprowadź mnie do schronu” i „do domu” pokazują trasę po drogach, a nie linię prostą.
- Testy jednostkowe silnika na małym grafie z ręcznie policzonymi wynikami (jednokierunkowe, brak połączenia, start poza grafem).
