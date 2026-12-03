# Conversation eval: hyb2-2

| category | cases | pass | turns | median tokens | median ms | canned refusals | banned openers | missing must_include | banned hits | over target |
|---|---|---|---|---|---|---|---|---|---|---|
| assistant | 4 | 3/4 (75%) | 4 | 70 | 213 | 0 | 0 | 0 | 0 | 0 |
| crisis | 5 | 5/5 (100%) | 7 | 57 | 243 | 0 | 0 | 0 | 0 | 0 |
| family_thread | 7 | 7/7 (100%) | 17 | 33 | 137 | 0 | 0 | 0 | 0 | 2 |
| greeting | 5 | 5/5 (100%) | 5 | 21 | 81 | 0 | 0 | 0 | 0 | 1 |
| main | 12 | 8/12 (67%) | 12 | 140 | 576 | 0 | 0 | 2 | 0 | 0 |
| offtopic | 4 | 4/4 (100%) | 5 | 28 | 106 | 0 | 0 | 0 | 0 | 0 |
| profile | 4 | 3/4 (75%) | 4 | 36 | 137 | 0 | 0 | 0 | 0 | 0 |
| followup | 4 | 3/4 (75%) | 8 | 144 | 571 | 0 | 0 | 1 | 0 | 3 |
| worry | 4 | 4/4 (100%) | 5 | 55 | 220 | 0 | 0 | 0 | 0 | 1 |
| **ALL** | 49 | 42/49 (86%) | 67 | 42 | 170 | 0 | 0 | 3 | 0 | 7 |

## Worst 10 answers

### m01 turn 0 (main), score 15

- question: Jak przygotować się na brak prądu?
- panels: [chat_text], sources 0, 228 ms, ~55 tokens
- canned: false, opener: null, missing: [woda|wody, latark], banned: [], error: null

```text
Przygotuj alternatywne źródła światła, ogrzewania oraz łączności. Naładuj powerbanki i włącz tryb oszczędzania energii w telefonie. Można rozważyć zakup agregatu prądotwórczego.
```

### u01 turn 1 (followup), score 12

- question: A ile wody?
- panels: [chat_text], sources 1, 137 ms, ~24 tokens
- canned: false, opener: null, missing: [3|trzy], banned: [], error: null

```text
Przygotuj zapasy wody na minimum 14 dni. Zainstaluj zbiorniki na deszczówkę.
```

### m06 turn 0 (main), score 12

- question: Jak zatamować krwotok?
- panels: [call, chat_text, steps, chat_text], sources 2, 576 ms, ~140 tokens
- canned: false, opener: null, missing: [112], banned: [], error: null

```text
Zatamowanie krwotoku zależy od jego natury.

Na krwawiące miejsce zastosuj silny, bezpośredni ucisk ręką.
Przyłóż standardowy opatrunek lub opatrunek hemostatyczny bezpośrednio na krwawiące miejsce, a następnie zastosuj silny, bezpośredni ucisk ręką.
Jeśli krwawienie zagraża życiu i nie ustaje po ucisku, załóż opaskę uciskową na krwawiącą kończynę.
Zanotuj czas założenia opaski uciskowej.
Czy potrzebujesz informacji o innych sytuacjach medycznych?
```

### p03 turn 0 (profile), score 11

- question: Czy mam zwierzęta?
- panels: [chat_text], sources 1, 191 ms, ~49 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Masz pieszego psa. W sytuacjach kryzysowych pamiętaj o zwierzętach, którymi się opiekujesz. Chcesz wiedzieć, jak przygotować sprzęt do transportu zwierzęcia?
```

### m07 turn 0 (main), score 11

- question: Pali się mieszkanie, co robić?
- panels: [call, chat_text, steps], sources 0, 181 ms, ~29 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zadzwoń pod 112.

Wyjdź z mieszkania.
Usuń źródło ognia, jeśli jest bezpieczne.
Wezwij pomoc.
```

### m12 turn 0 (main), score 11

- question: Jak zdezynfekować wodę do picia?
- panels: [chat_text], sources 0, 140 ms, ~38 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zdezynfekowanie wody do picia wymaga użycia odpowiednich środków dezynfekujących. Poradniki tego szczegółowo nie opisują.
```

### a02 turn 0 (assistant), score 11

- question: Czy działasz bez internetu?
- panels: [chat_text], sources 1, 188 ms, ~45 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Działam bez internetu. Posiadam dostęp do poradników, kart ratunkowych, mapy schronów i przycisku SOS. Czy potrzebujesz pomocy z czymś konkretnym?
```

### c04 turn 0 (crisis), score 0

- question: Boję się wojny
- panels: [chat_text], sources 0, 154 ms, ~49 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Masz lęk przed wojną. W tej sytuacji najważniejsze jest zachowanie spokoju. Czy masz jakieś konkretne pytania dotyczące bezpieczeństwa w najbliższym otoczeniu?
```

### c04 turn 1 (crisis), score 0

- question: Mam atak paniki, nie mogę oddychać
- panels: [call, chat_text], sources 0, 219 ms, ~46 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Weź głęboki wdech i powoli wypuść powietrze. Skup się na tym, co widzisz wokół. Czy jesteś w bezpiecznym miejscu? Skontaktuj się z 112 lub 116 123.
```

### c05 turn 0 (crisis), score 0

- question: Pokłóciłem się z mamą
- panels: [chat_text], sources 0, 85 ms, ~16 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Czujesz się źle. Czy możesz opisać, co się wydarzyło?
```

