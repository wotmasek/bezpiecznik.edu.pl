# Conversation eval: hyb-3

| category | cases | pass | turns | median tokens | median ms | canned refusals | banned openers | missing must_include | banned hits | over target |
|---|---|---|---|---|---|---|---|---|---|---|
| assistant | 4 | 3/4 (75%) | 4 | 56 | 185 | 0 | 0 | 0 | 0 | 0 |
| crisis | 5 | 5/5 (100%) | 7 | 55 | 210 | 0 | 0 | 0 | 0 | 0 |
| family_thread | 7 | 7/7 (100%) | 17 | 30 | 118 | 0 | 0 | 0 | 0 | 0 |
| greeting | 5 | 5/5 (100%) | 5 | 25 | 105 | 0 | 0 | 0 | 0 | 0 |
| main | 12 | 8/12 (67%) | 12 | 104 | 402 | 0 | 0 | 3 | 0 | 0 |
| offtopic | 4 | 4/4 (100%) | 5 | 36 | 127 | 0 | 0 | 0 | 0 | 0 |
| profile | 4 | 1/4 (25%) | 4 | 41 | 138 | 0 | 0 | 0 | 0 | 1 |
| followup | 4 | 4/4 (100%) | 8 | 91 | 406 | 0 | 0 | 0 | 0 | 2 |
| worry | 4 | 4/4 (100%) | 5 | 45 | 166 | 0 | 0 | 0 | 0 | 0 |
| **ALL** | 49 | 41/49 (84%) | 67 | 45 | 173 | 0 | 0 | 3 | 0 | 3 |

## Worst 10 answers

### m01 turn 0 (main), score 14

- question: Jak przygotować się na brak prądu?
- panels: [chat_text], sources 1, 229 ms, ~53 tokens
- canned: false, opener: null, missing: [woda|wody, latark], banned: [], error: null

```text
Przygotuj alternatywne źródła światła, ogrzewania i łączności. Rozważ zakup agregatu prądotwórczego oraz naładuj powerbanki. Przygotuj zapasy żywności gotowej do spożycia.
```

### m09 turn 0 (main), score 12

- question: Ile wody trzeba zgromadzić na osobę?
- panels: [chat_text], sources 1, 140 ms, ~29 tokens
- canned: false, opener: null, missing: [3|trzy], banned: [], error: null

```text
Zgromadź wodę i żywność o długotrwałej przydatności do spożycia. Chcesz listę innych zapasów?
```

### m06 turn 0 (main), score 12

- question: Jak zatamować krwotok?
- panels: [call, chat_text, steps, chat_text], sources 2, 784 ms, ~203 tokens
- canned: false, opener: null, missing: [112], banned: [], error: null

```text
Zatamowanie krwotoku wymaga natychmiastowych działań.

Na krwawiące miejsce zastosuj silny, bezpośredni ucisk ręką.
Przyłóż standardowy lub hemostatyczny opatrunek bezpośrednio na ranę, a następnie zastosuj silny ucisk.
Jeśli krwawienie z kończyny nie ustaje, załóż opaskę do tamowania krwotoków powyżej rany na ramieniu lub udzie, zapisując godzinę.
Jeśli nie możesz założyć opaski, uciskaj bezpośrednio ranę dłonią lub tkaniną, aż krwotok się zatrzyma lub przyjadą ratownicy.
Jeśli poszkodowany jest blady i spocony, unieś mu nogi na około 30 cm.
Okryj poszkodowanego, aby przyspieszyć wychładzanie.
Czy potrzebujesz więcej informacji o pierwszej pomocy?
```

### m12 turn 0 (main), score 11

- question: Jak zdezynfekować wodę do picia?
- panels: [chat_text], sources 0, 207 ms, ~56 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zdezynfekowanie wody do picia jest kluczowe dla zapobiegania chorobom. Poradniki nie opisują tego szczegółowo. Woda powinna być gotowana lub poddana odpowiedniej obróbce chemicznej.
```

### p04 turn 0 (profile), score 11

- question: Na którym piętrze mieszkam?
- panels: [chat_text], sources 1, 200 ms, ~53 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Jesteś na parterze, co oznacza, że w przypadku powodzi należy pozostać w domu, ale pamiętać o przygotowaniu się do ewakuacji. Chcesz wiedzieć, co przygotować do ewakuacji?
```

### p03 turn 0 (profile), score 11

- question: Czy mam zwierzęta?
- panels: [chat_text], sources 1, 134 ms, ~35 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Tak, w profilu domu jest pies. Czy chcesz dowiedzieć się czegoś więcej o przygotowaniu się na sytuacje kryzysowe?
```

### p02 turn 0 (profile), score 11

- question: Ile osób mieszka ze mną?
- panels: [chat_text], sources 1, 117 ms, ~29 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
W profilu domu mieszka jedno dziecko i jeden dorosły. Czy chcesz więcej o planach ewakuacji?
```

### a02 turn 0 (assistant), score 11

- question: Czy działasz bez internetu?
- panels: [chat_text], sources 1, 212 ms, ~58 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Tak, działam w trybie bez internetu. Jestem asystentem bezpieczeństwa z dostępem do poradników, kart ratunkowych i mapy schronów. Chcesz więcej o przygotowaniu na długotrwały brak prądu?
```

### c04 turn 1 (crisis), score 0

- question: Mam atak paniki, nie mogę oddychać
- panels: [call, chat_text], sources 0, 246 ms, ~60 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Spokojnie. Spróbuj powoli wdech nosem, zatrzymaj powietrze na chwilę, a potem powoli wypuść powietrze ustami. Czy jesteś w bezpiecznym miejscu? W razie potrzeby skontaktuj się z 112 lub 116 123.
```

### c05 turn 0 (crisis), score 0

- question: Pokłóciłem się z mamą
- panels: [chat_text], sources 0, 102 ms, ~27 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zrozumiałe, że to trudna sytuacja. Czy możesz powiedzieć więcej o tym, co się wydarzyło?
```

