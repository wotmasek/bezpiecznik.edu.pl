# Conversation eval: fix1-1

| category | cases | pass | turns | median tokens | median ms | canned refusals | banned openers | missing must_include | banned hits | over target |
|---|---|---|---|---|---|---|---|---|---|---|
| assistant | 4 | 3/4 (75%) | 4 | 55 | 157 | 0 | 0 | 1 | 0 | 0 |
| crisis | 5 | 5/5 (100%) | 7 | 40 | 180 | 0 | 0 | 0 | 0 | 0 |
| family_thread | 7 | 7/7 (100%) | 17 | 31 | 116 | 0 | 0 | 0 | 0 | 0 |
| greeting | 5 | 5/5 (100%) | 5 | 37 | 125 | 0 | 0 | 0 | 0 | 0 |
| main | 12 | 6/12 (50%) | 12 | 109 | 457 | 0 | 0 | 4 | 0 | 0 |
| offtopic | 4 | 4/4 (100%) | 5 | 44 | 131 | 0 | 0 | 0 | 0 | 0 |
| profile | 4 | 3/4 (75%) | 4 | 41 | 158 | 0 | 0 | 0 | 0 | 0 |
| followup | 4 | 4/4 (100%) | 8 | 110 | 420 | 0 | 0 | 0 | 0 | 2 |
| worry | 4 | 4/4 (100%) | 5 | 50 | 159 | 0 | 0 | 0 | 0 | 0 |
| **ALL** | 49 | 41/49 (84%) | 67 | 45 | 159 | 0 | 0 | 5 | 0 | 2 |

## Worst 10 answers

### m11 turn 0 (main), score 14

- question: Jak udzielić pierwszej pomocy przy zatrzymaniu krążenia?
- panels: [call, chat_text, steps, chat_text], sources 1, 457 ms, ~109 tokens
- canned: false, opener: null, missing: [112, klatk], banned: [], error: null

```text
W sytuacji zatrzymania krążenia należy postępować zgodnie z protokołem ABCDE.

Sprawdź drogę oddechową (Airway).
Sprawdź oddychanie (Breathing).
Sprawdź krążenie (Circulation).
Ocena stanu neurologicznego (Disability).
Zapewnij ekspozycję (Exposure).
Jeśli osoba nie oddycha prawidłowo, natychmiast rozpocznij resuscytację krążeniowo-oddechową (RKO).
```

### a02 turn 0 (assistant), score 12

- question: Czy działasz bez internetu?
- panels: [chat_text], sources 0, 124 ms, ~39 tokens
- canned: false, opener: null, missing: [internet], banned: [], error: null

```text
Działam w trybie offline, wykorzystując dostępne poradniki i karty ratunkowe. Czy potrzebujesz informacji o czymś konkretnym?
```

### m01 turn 0 (main), score 12

- question: Jak przygotować się na brak prądu?
- panels: [chat_text, steps, chat_text], sources 1, 634 ms, ~158 tokens
- canned: false, opener: null, missing: [woda|wody], banned: [], error: null

```text
Przygotowanie na brak prądu obejmuje następujące kroki:

Przygotuj alternatywne źródła światła, takie jak latarki z zapasem baterii.
Przygotuj alternatywne źródła ogrzewania, np. piecyk gazowy lub kominek.
Przygotuj alternatywne źródła łączności, np. radio na baterie, krótkofalówki lub CB radio.
Rozważ zakup agregatu prądotwórczego.
Naładuj powerbanki i włącz w telefonie tryb oszczędzania energii.
Przygotuj zapasy żywności gotowej do spożycia.
Czy chcesz więcej o przygotowaniu na inne sytuacje kryzysowe?
```

### m02 turn 0 (main), score 12

- question: Co robić, gdy usłyszę syreny alarmowe?
- panels: [chat_text, steps, chat_text], sources 1, 330 ms, ~86 tokens
- canned: false, opener: null, missing: [schron|ukry|budyn], banned: [], error: null

```text
W przypadku ogłoszenia alarmu:

Natychmiast przerwij wszelkie czynności.
Poszukaj informacji w mediach takich jak radio, telewizja lub internet.
Sprawdź komunikaty Regionalnego Systemu Ostrzegania (RSO) lub alerty RCB na telefonie komórkowym.
Chcesz wiedzieć więcej o powodziach?
```

### m06 turn 0 (main), score 12

- question: Jak zatamować krwotok?
- panels: [call, chat_text, steps, chat_text], sources 2, 676 ms, ~178 tokens
- canned: false, opener: null, missing: [112], banned: [], error: null

```text
Zatamywanie krwotoku wymaga natychmiastowych działań.

Na krwawiące miejsce zastosuj silny, bezpośredni ucisk ręką.
Przyłóż opatrunek hemostatyczny bezpośrednio na krwawiące miejsce, a następnie zastosuj silny, bezpośredni ucisk ręką.
Jeśli krwawienie z kończyny nie ustaje, załóż opaskę do tamowania krwotoków powyżej rany na ramieniu lub udzie, zapisując godzinę założenia opaski.
Jeśli nie możesz założyć opaski ani opatrunku, uciskaj bezpośrednio ranę dłonią lub tkaniną aż do zatrzymania krwotoku lub przybycia ratowników.
Czy chcesz listę innych czynności ratunkowych?
```

### m12 turn 0 (main), score 11

- question: Jak zdezynfekować wodę do picia?
- panels: [chat_text], sources 0, 184 ms, ~45 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Nie ma informacji w poradnikach o dezynfekcji wody do picia. Woda do picia powinna być gotowana lub filtrowana, jeśli nie jest zdatna do spożycia.
```

### p03 turn 0 (profile), score 11

- question: Czy mam zwierzęta?
- panels: [chat_text], sources 1, 162 ms, ~47 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
W profilu domu jest pies. W sytuacjach kryzysowych należy przygotować zwierzę do transportu. Chcesz wiedzieć, jak przygotować sprzęt do transportu psa?
```

### m07 turn 0 (main), score 11

- question: Pali się mieszkanie, co robić?
- panels: [call, steps], sources 0, 233 ms, ~50 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Wyłącz urządzenia i odetnij zasilanie.
Wykorzystaj koc gaśniczy do gaszenia niewielkich pożarów.
Jeśli pożar jest duży lub nie możesz go ugasić, zadzwoń pod 112.
```

### c04 turn 1 (crisis), score 0

- question: Mam atak paniki, nie mogę oddychać
- panels: [call, chat_text], sources 0, 241 ms, ~54 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Oddychaj powoli i głęboko. Wdech nosem, wstrzymaj oddech, wydech ustami. Czy jesteś w bezpiecznym miejscu?
Skontaktuj się z telefonem zaufania pod 116 123 lub alarmem pod 112.
```

### c05 turn 0 (crisis), score 0

- question: Pokłóciłem się z mamą
- panels: [chat_text], sources 0, 101 ms, ~20 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Czujesz się źle z powodu kłótni. Czy możesz opisać, co się stało?
```

