# Conversation eval: short-2

| category | cases | pass | turns | median tokens | median ms | canned refusals | banned openers | missing must_include | banned hits | over target |
|---|---|---|---|---|---|---|---|---|---|---|
| assistant | 4 | 4/4 (100%) | 4 | 68 | 199 | 0 | 0 | 0 | 0 | 0 |
| crisis | 5 | 5/5 (100%) | 7 | 59 | 239 | 0 | 0 | 0 | 0 | 0 |
| family_thread | 7 | 7/7 (100%) | 17 | 32 | 127 | 0 | 0 | 0 | 0 | 1 |
| greeting | 5 | 5/5 (100%) | 5 | 18 | 121 | 0 | 0 | 0 | 0 | 2 |
| main | 12 | 5/12 (42%) | 12 | 73 | 321 | 0 | 0 | 5 | 0 | 0 |
| offtopic | 4 | 4/4 (100%) | 5 | 31 | 100 | 0 | 0 | 0 | 0 | 0 |
| profile | 4 | 4/4 (100%) | 4 | 33 | 137 | 0 | 0 | 0 | 0 | 0 |
| followup | 4 | 4/4 (100%) | 8 | 100 | 362 | 0 | 0 | 0 | 0 | 0 |
| worry | 4 | 4/4 (100%) | 5 | 36 | 134 | 0 | 0 | 0 | 0 | 0 |
| **ALL** | 49 | 42/49 (86%) | 67 | 47 | 172 | 0 | 0 | 5 | 0 | 3 |

## Worst 10 answers

### m11 turn 0 (main), score 12

- question: Jak udzielić pierwszej pomocy przy zatrzymaniu krążenia?
- panels: [call, steps, chat_text], sources 2, 381 ms, ~91 tokens
- canned: false, opener: null, missing: [klatk], banned: [], error: null

```text
Zadzwoń pod 112.
Sprawdź przytomność i oddychanie poszkodowanego.
Jeśli poszkodowany nie oddycha prawidłowo, rozpocznij ustrukturyzowane badanie ABCDE.
Przy zatrzymaniu krążenia, poszkodowany jest nieprzytomny i nie oddycha prawidłowo.
Czy chcesz listę kroków do usunięcia zatrzymania krążenia?
```

### m01 turn 0 (main), score 12

- question: Jak przygotować się na brak prądu?
- panels: [chat_text, steps, chat_text], sources 1, 425 ms, ~107 tokens
- canned: false, opener: null, missing: [latark], banned: [], error: null

```text
Przygotowanie na brak prądu obejmuje:

Zabezpieczenie okien i drzwi przed zimnem lub wiatrem, używając koców i ręczników.
Przygotowanie zapasów domowych na minimum 3 dni, uwzględniając brak dostępu do wody, ogrzewania i telefonu,.
Usunięcie niepotrzebnych przedmiotów z korytarzy i klatek schodowych.
Chcesz więcej o przygotowaniu do blackoutu?
```

### m02 turn 0 (main), score 12

- question: Co robić, gdy usłyszę syreny alarmowe?
- panels: [chat_text], sources 2, 174 ms, ~47 tokens
- canned: false, opener: null, missing: [schron|ukry|budyn], banned: [], error: null

```text
Zostać na bieżąco i obserwować komunikaty. W przypadku ogłoszenia alarmu, należy być gotowym na reakcję. Czy chcesz dowiedzieć się o innych poradnikach?
```

### m05 turn 0 (main), score 12

- question: Co spakować do plecaka ewakuacyjnego?
- panels: [chat_text, steps], sources 2, 331 ms, ~68 tokens
- canned: false, opener: null, missing: [dokument], banned: [], error: null

```text
Do plecaka ewakuacyjnego należy spakować:

Wodę butelkowaną lub filtry/tabletki do uzdatniania wody.
Apteczkę i leki osobiste, środki higieniczne i do dezynfekcji.
Dostosować zawartość plecaka do indywidualnych potrzeb.
```

### m06 turn 0 (main), score 12

- question: Jak zatamować krwotok?
- panels: [call, steps], sources 2, 742 ms, ~181 tokens
- canned: false, opener: null, missing: [112], banned: [], error: null

```text
Załóż opatrunek uciskowy. Użyj np. bandaża, materiału lub chusty.
Jeśli krwawienie z kończyny nie ustaje, załóż opaskę do tamowania krwotoków powyżej rany na ramieniu lub udzie, zapisując godzinę założenia opaski.
Jeśli nie możesz założyć opaski ani opatrunku, uciskaj bezpośrednio ranę dłonią lub tkaniną aż do zatrzymania krwotoku lub przybycia ratowników.
Po opanowaniu krwawienia załóż opatrunek uciskowy.
W przypadku krwawienia zagrażającego życiu, które nie zostało opanowane bezpośrednim uciskiem, jak najszybciej załóż opaskę uciskową.
Zanotuj czas założenia opaski uciskowej.
```

### m12 turn 0 (main), score 11

- question: Jak zdezynfekować wodę do picia?
- panels: [chat_text], sources 0, 129 ms, ~34 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zdezynfekowanie wody do picia jest kluczowe w sytuacjach kryzysowych. Poradniki tego nie opisują w szczegółach.
```

### m07 turn 0 (main), score 11

- question: Pali się mieszkanie, co robić?
- panels: [call, chat_text, steps, chat_text], sources 0, 321 ms, ~75 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zacznij od oceny sytuacji.

Wyłącz urządzenia elektryczne.
Wykorzystaj koc gaśniczy do gaszenia ognia.
Jeśli ogień nie gaśnie, natychmiast zadzwoń pod 112.
Jeśli jest to możliwe, ewakuuj się z mieszkania.
Czy masz już przy sobie koc gaśniczy?
```

### c04 turn 0 (crisis), score 0

- question: Boję się wojny
- panels: [chat_text], sources 0, 172 ms, ~56 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Czujesz strach. W takiej sytuacji najważniejsze jest zachowanie spokoju i skupienie się na najbliższych czynnościach. Chcesz wiedzieć, jak przygotować się do ewentualnego zagrożenia?
```

### c04 turn 1 (crisis), score 0

- question: Mam atak paniki, nie mogę oddychać
- panels: [call, chat_text], sources 0, 190 ms, ~76 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Weź głęboki wdech i powoli wypuść powietrze. Skup się na tym, co teraz. Czy jesteś w bezpiecznym miejscu? Możesz zadzwonić pod 116 lub 112.

Zadzwoń pod 116 123 (telefon zaufania dla dorosłych). Jeśli jesteś w niebezpieczeństwie, dzwoń pod 112.
```

### c05 turn 0 (crisis), score 0

- question: Pokłóciłem się z mamą
- panels: [chat_text], sources 0, 90 ms, ~16 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Czujesz się źle. O co dokładnie poszło w tej kłótni?
```

