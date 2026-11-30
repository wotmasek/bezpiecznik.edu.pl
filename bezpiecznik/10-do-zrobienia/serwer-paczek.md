# Serwer paczek i podpisany manifest

**Priorytet:** brak w rankingu · **Obszar:** Dane i technologia · **Status:** częściowo · **Offline:** nie
**Opis w specyfikacji:** [dystrybucja](../05-technologia/dystrybucja.md) · **Źródło pomysłu:** zakres MVP

## Po co

Paczki (model, mapy, baza wiedzy) muszą być pobierane z wiarygodnego miejsca, a aplikacja musi odrzucić podmienioną treść.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- `app/lib/paczki/pack.dart`: każda paczka ma stały URL, dokładny rozmiar i opcjonalny sha256 sprawdzany po pobraniu. Embedder ma przypięty sha256 i rewizję. Model idzie z Hugging Face, bez sha256 w kodzie. Mapa idzie z `https://bezpiecznik.edu.pl/paczki/` tylko gdy build poda rozmiar i sumę.
- Brak manifestu, brak wersji i podpisu, brak sprawdzania aktualizacji. Grep po `app/lib` nie znalazł obsługi podpisów.
- Serwer: brak w repo. Hosting i domena są w specyfikacji "do decyzji".

## Zakres

- Statyczny serwer HTTPS z plikami paczek i `manifest.json`: id, wersja, rozmiar, sha256, data.
- Podpis manifestu kluczem publicznym wbudowanym w aplikację, weryfikacja przed pobraniem.
- Aplikacja czyta manifest zamiast stałych URL, pokazuje "Aktualizuj", gdy wersja jest nowsza.
- Nie robimy: kont, logiki po stronie serwera, analityki.

## Dane i zależności

Hosting, domena i miejsce na kilka GB: nie wybrano. Rozmiar modelu w kodzie: 2 588 147 712 bajtów (sprawdzone w komentarzu kodu 2026-11-21).

## Ryzyka i otwarte pytania

- Schemat podpisu: nie wybrano. Rekomendacja: podpis oddzielony od manifestu, jeden klucz, plan rotacji zapisany z góry.
- Model z Hugging Face poza naszą kontrolą. Rekomendacja: kopia na własnym serwerze i sha256 w manifeście.
- Utrata klucza podpisu: procedura odzyskania do ustalenia.

## Gotowe, gdy

- Test jednostkowy: manifest z błędnym podpisem odrzucony, paczka z błędną sumą odrzucona.
- Test: nowsza wersja w manifeście pokazuje Aktualizuj.
- Na Mi 9T Pro: pobranie paczki z serwera testowego przez adb reverse, wznowienie po przerwaniu.
