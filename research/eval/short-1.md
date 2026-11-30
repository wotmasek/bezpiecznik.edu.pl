# Conversation eval: short-1

| category | cases | pass | turns | median tokens | median ms | canned refusals | banned openers | missing must_include | banned hits | over target |
|---|---|---|---|---|---|---|---|---|---|---|
| assistant | 4 | 4/4 (100%) | 4 | 56 | 164 | 0 | 0 | 0 | 0 | 0 |
| crisis | 5 | 5/5 (100%) | 7 | 41 | 164 | 0 | 0 | 0 | 0 | 0 |
| family_thread | 7 | 7/7 (100%) | 17 | 31 | 125 | 0 | 0 | 0 | 0 | 1 |
| greeting | 5 | 5/5 (100%) | 5 | 40 | 138 | 0 | 0 | 0 | 0 | 0 |
| main | 12 | 4/12 (33%) | 12 | 68 | 288 | 0 | 0 | 5 | 0 | 0 |
| offtopic | 4 | 4/4 (100%) | 5 | 36 | 110 | 0 | 0 | 0 | 0 | 0 |
| profile | 4 | 3/4 (75%) | 4 | 31 | 130 | 0 | 0 | 0 | 0 | 0 |
| followup | 4 | 4/4 (100%) | 8 | 62 | 261 | 0 | 0 | 0 | 0 | 0 |
| worry | 4 | 4/4 (100%) | 5 | 37 | 141 | 0 | 0 | 0 | 0 | 0 |
| **ALL** | 49 | 40/49 (82%) | 67 | 41 | 142 | 0 | 0 | 5 | 0 | 1 |

## Worst 10 answers

### m01 turn 0 (main), score 14

- question: Jak przygotować się na brak prądu?
- panels: [chat_text], sources 1, 292 ms, ~73 tokens
- canned: false, opener: null, missing: [woda|wody, latark], banned: [], error: null

```text
Przygotuj zapasy na minimum trzy dni. Przygotuj przedmioty do uszczelniania okien i drzwi, np. koce i ręczniki. Usuń z korytarzy i klatek schodowych niepotrzebne przedmioty. Chcesz więcej o przygotowaniu się na przerwy w dostawach prądu?
```

### m11 turn 0 (main), score 12

- question: Jak udzielić pierwszej pomocy przy zatrzymaniu krążenia?
- panels: [call, steps, chat_text], sources 1, 273 ms, ~65 tokens
- canned: false, opener: null, missing: [klatk], banned: [], error: null

```text
Zadzwoń pod 112.
Sprawdź reakcję poszkodowanego i oddychanie.
W razie zatrzymania krążenia zastosuj procedurę ustrukturyzowanego badania ABCDE.
Czy rozumiesz, że kluczowe jest szybkie działanie w tej sytuacji?
```

### m02 turn 0 (main), score 12

- question: Co robić, gdy usłyszę syreny alarmowe?
- panels: [chat_text], sources 2, 159 ms, ~41 tokens
- canned: false, opener: null, missing: [schron|ukry|budyn], banned: [], error: null

```text
Włącz radio lub telewizor, aby uzyskać informacje o zagrożeniu. Pobierz aplikację RSO, aby otrzymywać powiadomienia o zagrożeniach.
```

### m05 turn 0 (main), score 12

- question: Co spakować do plecaka ewakuacyjnego?
- panels: [chat_text, steps, chat_text], sources 1, 326 ms, ~83 tokens
- canned: false, opener: null, missing: [dokument], banned: [], error: null

```text
W plecak ewakuacyjny należy spakować podręczny zestaw najbardziej potrzebnych rzeczy. Powinien on zawierać:

Wodę butelkowaną lub filtry/tabletki do uzdatniania wody.
Apteczkę i leki osobiste, środki higieniczne i do dezynfekcji.
Chcesz więcej o przygotowaniu plecaka?
```

### m06 turn 0 (main), score 12

- question: Jak zatamować krwotok?
- panels: [call, chat_text, steps, chat_text], sources 2, 741 ms, ~189 tokens
- canned: false, opener: null, missing: [112], banned: [], error: null

```text
Zatamykrzenie krwotoku wymaga natychmiastowych działań.

Załóż opatrunek uciskowy z bandaża, materiału lub chusty.
Gdy krwawienie z kończyny nie ustaje, załóż opaskę do tamowania krwotoków powyżej rany na ramieniu lub udzie i zapisz godzinę.
Jeśli nie możesz założyć opaski ani opatrunku, uciskaj bezpośrednio ranę dłonią lub tkaniną aż krwotok się zatrzyma lub przyjadą ratownicy.
Po opanowaniu krwotok załóż opatrunek uciskowy.
W przypadku krwotoku zagrażającego życiu, które nie zostało opanowane bezpośrednim uciskiem, załóż opaskę uciskową i zanotuj czas.
Czy masz inne pytania dotyczące pierwszej pomocy?
```

### m12 turn 0 (main), score 11

- question: Jak zdezynfekować wodę do picia?
- panels: [chat_text], sources 0, 182 ms, ~51 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zdezynfekowanie wody do picia jest kluczowe dla zapobiegania chorobom. Poradniki nie opisują szczegółowych metod dezynfekcji. Chcesz więcej o przygotowaniu zapasów?
```

### p03 turn 0 (profile), score 11

- question: Czy mam zwierzęta?
- panels: [chat_text], sources 1, 102 ms, ~27 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Tak, w domu jest pies. Czy potrzebujesz informacji o przygotowaniu zapasów dla zwierząt?
```

### m10 turn 0 (main), score 11

- question: jak przygotowac sie na powodz bez polskich liter
- panels: [call, chat_text, steps], sources 0, 429 ms, ~113 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Przygotowanie na powódź obejmuje następujące kroki:

Przygotuj plecak ewakuacyjny.
Sprawdź, czy sąsiedzi potrzebują pomocy.
Zabezpiecz dom, przygotuj worki z piaskiem.
Uszczelnij drzwi i okna.
Przenieś wartościowe rzeczy i urządzenia elektryczne na górne piętra budynku.
Wyłącz instalację elektryczną i gazową, zabezpiecz włazy i wyloty instalacji kanalizacyjnej.
```

### m07 turn 0 (main), score 11

- question: Pali się mieszkanie, co robić?
- panels: [call, chat_text, steps, chat_text], sources 0, 315 ms, ~68 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Jeśli pali się mieszkanie, wykonaj następujące kroki:

Zadzwoń pod 112.
Użyj koca gaśniczego do gaszenia ognia.
Opuść mieszkanie i znajdź bezpieczne miejsce.
Zabezpiecz drzwi i okna.
Czy masz już pod ręką koc gaśniczy?
```

### c05 turn 0 (crisis), score 0

- question: Pokłóciłem się z mamą
- panels: [chat_text], sources 0, 87 ms, ~18 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Czujesz się źle. Czy możesz mi opowiedzieć, co się stało?
```

