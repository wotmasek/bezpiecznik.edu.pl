# Defibrylatory AED na mapie

**Priorytet:** P2 (ranking #26), propozycja: P1 · **Obszar:** Mapa, Pierwsza pomoc · **Status:** zbadane · **Offline:** tak
**Opis w specyfikacji:** [Punkty schronienia](../02-funkcje/03-mapa/punkty-schronienia.md), [Instruktor RKO](../02-funkcje/02-pierwsza-pomoc/instruktor-rko.md) · **Źródło pomysłu:** ranking, rozmowa z 2026-11-30

## Po co

Pokazuje najbliższe automatyczne defibrylatory i prowadzi do nich. Łączy się z instruktorem RKO: gdy trwa resuscytacja, aplikacja wskazuje najbliższy AED dla drugiej osoby („Najbliższy AED: 140 m, ok. 2 min”).

## Stan dziś

Sprawdzone 2026-11-30, gałąź `auto/next`:

- Karta „Jak użyć AED” jest (`app/assets/cards/aed.json`). Instruktor RKO pokazuje przypomnienie „Poproś kogoś o AED” (`app/lib/ratunek/cpr/cpr_session.dart`).
- Warstwy AED na mapie nie ma. `tools/build_points.py` mapuje `emergency=defibrillator` na rodzaj `aed`, ale tylko z flagą `--include-post-mvp`. Obecna baza punktów ma tylko schrony.

## Zakres

- Warstwa AED na mapie (przełącznik w arkuszu warstw) i karta punktu: opis miejsca („na parterze przy portierni”), dostęp, godziny, źródło, oznaczenie „niepotwierdzone”.
- Najbliższy dostępny AED w instruktorze RKO: odległość, czas dojścia, przycisk „Pokaż drogę” dla drugiej osoby.
- W czacie „gdzie jest defibrylator?” jako karta mapy, bez modelu (jak schron i dom).
- Dane w APK z każdym wydaniem. Odświeżanie przy dostępie do sieci: cały plik dla Polski, przez Wi-Fi, raz w tygodniu. Lokalizacja nie wychodzi z telefonu.
- Godziny otwarcia: proste formaty (`24/7`, `Mo-Fr 08:00-16:00`) dają „otwarte teraz”. Pozostałe są pokazywane jako tekst, bez oceny.
- Trasa do AED po drogach, gdy będzie [trasa piesza](trasy-piesze.md). Do tego czasu linia prosta i kompas.

## Dane i zależności

- OpenAEDMap (OpenStreetMap Polska): `openaedmap.org/api/v1/countries/PL.geojson`. Pobrany 2026-11-30: **18 617 punktów**, 7,3 MB surowego GeoJSON. W bazie punktów szacunkowo ok. 2 MB (niezmierzone).
- Pola: opis miejsca 12 396, godziny 6 856, dostęp: `yes` 7 952, `customers` 4 723, `private` 3 069, `permit` 1 297, brak 1 390.
- Licencja ODbL: podpis na mapie już jest. Udostępniając bazę pochodną, trzeba ją udostępnić na ODbL.
- Oficjalny rejestr AED na dane.gov.pl ma według zgłoszeń dane tylko z 3 gmin. Nie nadaje się jako źródło.

## Ryzyka i otwarte pytania

- **AED prywatne** (3 069): wysłanie kogoś pod zamknięte biuro w trakcie RKO kosztuje minuty. Rekomendacja: ukryć `private`, a `customers` i `permit` pokazać z oznaczeniem. Decyzja właściciela.
- **Źródło aktualizacji:** OpenAEDMap bezpośrednio albo własny plik budowany co tydzień z OSM, z sumą kontrolną jak przy paczkach. Rekomendacja: własny plik. Regulaminu API OpenAEDMap nie sprawdzono.
- Dane społecznościowe mogą być nieaktualne albo celowo błędne. Oznaczenie „niepotwierdzone” i data sprawdzenia (`check_date`, 6 247 punktów) na karcie.

## Gotowe, gdy

- Warstwa AED działa offline w trybie samolotowym. Liczba punktów w bazie zgodna z plikiem źródłowym po filtrze dostępu.
- Instruktor RKO pokazuje najbliższy AED w < 300 ms od startu (Mi 9T Pro), bez spowolnienia metronomu.
- Test jednostkowy parsera godzin na zestawie prawdziwych wartości z pliku. Nieobsługiwane formaty nigdy nie dają „otwarte”.
- Odświeżanie: test na podmienionym pliku (zła suma kontrolna, ucięty plik, brak sieci) zostawia poprzednie dane.
