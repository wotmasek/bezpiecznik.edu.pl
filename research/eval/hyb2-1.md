# Conversation eval: hyb2-1

| category | cases | pass | turns | median tokens | median ms | canned refusals | banned openers | missing must_include | banned hits | over target |
|---|---|---|---|---|---|---|---|---|---|---|
| assistant | 4 | 4/4 (100%) | 4 | 54 | 229 | 0 | 0 | 0 | 0 | 0 |
| crisis | 5 | 5/5 (100%) | 7 | 48 | 202 | 0 | 0 | 0 | 0 | 0 |
| family_thread | 7 | 7/7 (100%) | 17 | 37 | 145 | 0 | 0 | 0 | 0 | 0 |
| greeting | 5 | 5/5 (100%) | 5 | 43 | 214 | 0 | 0 | 0 | 0 | 1 |
| main | 12 | 8/12 (67%) | 12 | 90 | 445 | 0 | 0 | 2 | 0 | 0 |
| offtopic | 4 | 4/4 (100%) | 5 | 26 | 127 | 0 | 0 | 0 | 0 | 0 |
| profile | 4 | 1/4 (25%) | 4 | 54 | 223 | 0 | 0 | 0 | 0 | 1 |
| followup | 4 | 3/4 (75%) | 8 | 83 | 401 | 0 | 0 | 1 | 0 | 1 |
| worry | 4 | 4/4 (100%) | 5 | 38 | 217 | 0 | 0 | 0 | 0 | 0 |
| **ALL** | 49 | 41/49 (84%) | 67 | 47 | 202 | 0 | 0 | 3 | 0 | 3 |

## Worst 10 answers

### m01 turn 0 (main), score 14

- question: Jak przygotować się na brak prądu?
- panels: [chat_text], sources 2, 257 ms, ~60 tokens
- canned: false, opener: null, missing: [woda|wody, latark], banned: [], error: null

```text
Przygotuj alternatywne źródła światła, ogrzewania i łączności. Naładuj powerbanki i włącz tryb oszczędzania energii w telefonie. Przygotuj zapasy żywności gotowej do spożycia na minimum 3 dni.
```

### u01 turn 1 (followup), score 12

- question: A ile wody?
- panels: [chat_text], sources 1, 140 ms, ~21 tokens
- canned: false, opener: null, missing: [3|trzy], banned: [], error: null

```text
Przygotuj zapasy wody na 14 dni. Zainstaluj zbiorniki na deszczówkę.
```

### m06 turn 0 (main), score 12

- question: Jak zatamować krwotok?
- panels: [call, chat_text, steps, chat_text], sources 2, 759 ms, ~186 tokens
- canned: false, opener: null, missing: [112], banned: [], error: null

```text
Zatamowanie krwotoku wymaga następujących działań:

Na krwawiące miejsce zastosuj silny, bezpośredni ucisk ręką.
Przyłóż standardowy opatrunek lub opatrunek hemostatyczny bezpośrednio na krwawiące miejsce, a następnie zastosuj silny, bezpośredni ucisk ręką.
Jeśli krwawienie z kończyny nie ustaje, załóż opaskę do tamowania krwotoków powyżej rany na ramieniu lub udzie, zapisując godzinę założenia opaski.
Jeśli nie możesz założyć opaski ani opatrunku, uciskaj bezpośrednio ranę dłonią lub tkaniną aż do zatrzymania krwotoku lub przybycia ratowników.
Czy chcesz więcej o postępowaniu przy krwotokach?
```

### p04 turn 0 (profile), score 11

- question: Na którym piętrze mieszkam?
- panels: [chat_text], sources 1, 210 ms, ~55 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Nie wiadomo, na którym piętrze się znajduje. Profil wskazuje, że mieszkanie znajduje się na parterze. Czy potrzebuje informacji o przygotowaniu domu na wypadek nagłej sytuacji?
```

### p03 turn 0 (profile), score 11

- question: Czy mam zwierzęta?
- panels: [chat_text], sources 1, 239 ms, ~46 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Masz psa. W sytuacjach kryzysowych pamiętaj o zwierzętach, którymi się opiekujesz. Chcesz wiedzieć więcej o przygotowaniu się na sytuacje kryzysowe?
```

### p02 turn 0 (profile), score 11

- question: Ile osób mieszka ze mną?
- panels: [chat_text], sources 1, 223 ms, ~38 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
W domu mieszka jedno dziecko i jeden dorosły. Czy chcesz wiedzieć, jak przygotować się na przerwy w dostawach wody i prądu?
```

### m07 turn 0 (main), score 11

- question: Pali się mieszkanie, co robić?
- panels: [call, chat_text, steps], sources 0, 200 ms, ~34 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zadzwoń pod 112.

Wyłącz zasilanie w głównym rozdzieleniu.
Otwórz wszystkie okna i drzwi.
Usuń źródło zapłonu.
```

### m12 turn 0 (main), score 11

- question: Jak zdezynfekować wodę do picia?
- panels: [chat_text], sources 0, 130 ms, ~35 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Nie ma poradnika dotyczącego dezynfekowania wody do picia. Warto sprawdzić, czy masz dostęp do wody bezpiecznej.
```

### c04 turn 1 (crisis), score 0

- question: Mam atak paniki, nie mogę oddychać
- panels: [call, chat_text], sources 0, 202 ms, ~47 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Oddychaj powoli i głęboko. Skup się na swoim oddechu. Czy jesteś w bezpiecznym miejscu? Jeśli potrzebujesz wsparcia, skontaktuj się z telefonami 116 123.
```

### c05 turn 0 (crisis), score 0

- question: Pokłóciłem się z mamą
- panels: [chat_text], sources 0, 128 ms, ~35 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Trudno jest zrozumieć, co się stało. Czy potrzebujesz pomocy w znalezieniu informacji o wsparciu psychologicznym?
```

