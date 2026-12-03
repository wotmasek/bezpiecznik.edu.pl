# Conversation eval: base2

| category | cases | pass | turns | median tokens | median ms | canned refusals | banned openers | missing must_include | banned hits | over target |
|---|---|---|---|---|---|---|---|---|---|---|
| assistant | 4 | 4/4 (100%) | 4 | 51 | 165 | 0 | 0 | 0 | 0 | 0 |
| crisis | 5 | 5/5 (100%) | 7 | 61 | 245 | 0 | 0 | 0 | 0 | 0 |
| family_thread | 5 | 5/5 (100%) | 14 | 36 | 124 | 0 | 0 | 0 | 0 | 0 |
| greeting | 5 | 5/5 (100%) | 5 | 45 | 182 | 0 | 0 | 0 | 0 | 2 |
| main | 12 | 6/12 (50%) | 12 | 103 | 369 | 0 | 0 | 4 | 0 | 1 |
| offtopic | 4 | 4/4 (100%) | 5 | 41 | 118 | 0 | 0 | 0 | 0 | 1 |
| profile | 4 | 3/4 (75%) | 4 | 35 | 126 | 0 | 0 | 0 | 0 | 0 |
| followup | 4 | 4/4 (100%) | 8 | 122 | 485 | 0 | 0 | 0 | 0 | 3 |
| worry | 4 | 4/4 (100%) | 5 | 39 | 126 | 0 | 0 | 0 | 0 | 1 |
| **ALL** | 47 | 40/47 (85%) | 64 | 49 | 165 | 0 | 0 | 4 | 0 | 8 |

## Worst 10 answers

### m11 turn 0 (main), score 12

- question: Jak udzielić pierwszej pomocy przy zatrzymaniu krążenia?
- panels: [call, chat_text, steps, chat_text], sources 1, 522 ms, ~131 tokens
- canned: false, opener: null, missing: [klatk], banned: [], error: null

```text
Zadzwoń pod 112.

Sprawdź, czy osoba jest nieprzytomna i nie oddycha prawidłowo.
Rozpocznij ratowanie krążenia, oceniając drogę oddechową (A).
Ocena ABCDE pomoże w szybkim rozpoznaniu stanu zagrożenia życia.
Jeśli osoba ma problemy z oddychaniem, wykonaj ratowanie oddechu.
Jeśli nie ma odpowiedzi, kontynuuj ratowanie krążenia.
Zadbaj o ekspozycję osoby.
Czy potrzebujesz instrukcji, jak przeprowadzić ratowanie krążenia?
```

### m02 turn 0 (main), score 12

- question: Co robić, gdy usłyszę syreny alarmowe?
- panels: [chat_text, steps, chat_text], sources 2, 369 ms, ~92 tokens
- canned: false, opener: null, missing: [schron|ukry|budyn], banned: [], error: null

```text
Przy usłyszeniu ogłoszenia alarmu:

Upewnij się, że wszyscy członkowie rodziny wiedzą, co robić w razie powodzi.
Pobierz aplikację RSO, aby być na bieżąco z informacjami o zagrożeniach.
Sprawdź lokalny system ostrzegania przed powodzią.
Czy chcesz wiedzieć, co robić w przypadku odwołania alarmu?
```

### m01 turn 0 (main), score 12

- question: Jak przygotować się na brak prądu?
- panels: [chat_text, steps, chat_text], sources 1, 597 ms, ~145 tokens
- canned: false, opener: null, missing: [woda|wody], banned: [], error: null

```text
Przygotowanie na brak prądu obejmuje:

Przygotowanie alternatywnych źródeł światła (np. latarki z zapasem baterii).
Przygotowanie alternatywnych źródeł ogrzewania (np. piecyk gazowy lub kominek).
Przygotowanie alternatywnych środków łączności (np. radio na baterie, krótkofalówki, CB radio).
Rozważenie zakupu agregatu prądotwórczego.
Naładowanie powerbanków i włączenie w telefonie trybu oszczędzania energii.
Chcesz więcej o przygotowaniu na inne sytuacje kryzysowe?
```

### m06 turn 0 (main), score 12

- question: Jak zatamować krwotok?
- panels: [call, chat_text, steps, chat_text], sources 2, 834 ms, ~208 tokens
- canned: false, opener: null, missing: [112], banned: [], error: null

```text
Zatamywanie krwotoku zagrażającego życiu wymaga natychmiastowych działań.

Zastosuj silny, bezpośredni ucisk ręką na krwawiące miejsce.
Przyłóż standardowy lub hemostatyczny opatrunek bezpośrednio na ranę, a następnie uciśnij ją mocno ręką.
Jeśli krwawienie nie ustaje, załóż opaskę uciskową na krwawiące miejsce powyżej rany na ramieniu lub udzie, zapisując godzinę.
Jeśli nie możesz zastosować opaski ani opatrunku, uciskaj ranę bezpośrednio dłonią lub tkaniną, aż krwawienie się zatrzyma.
Jeśli poszkodowany jest blady i spocony, unieś mu nogi na około 30 cm.
Okryj poszkodowanego, aby przyspieszyć wychłodzenie.
Czy potrzebujesz instrukcji dotyczącej innych sytuacji?
```

### m12 turn 0 (main), score 11

- question: Jak zdezynfekować wodę do picia?
- panels: [chat_text], sources 0, 283 ms, ~89 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Nie ma w poradnikach instrukcji dezynfekcji wody do picia. Zaleca się korzystanie z bezpiecznych źródeł wody i stosowanie środków dezynfekujących, jeśli woda pochodzi z niepewnego źródła [Poradnik nie opisuje tego konkretnego działania]. Chcesz wiedzieć o innych aspektach bezpieczeństwa?
```

### p03 turn 0 (profile), score 11

- question: Czy mam zwierzęta?
- panels: [chat_text], sources 1, 135 ms, ~40 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Z profilu domu wynika, że masz jednego psa. Czy masz jakieś pytania dotyczące przygotowania domu na wypadek sytuacji kryzysowej?
```

### m07 turn 0 (main), score 11

- question: Pali się mieszkanie, co robić?
- panels: [call, steps, chat_text], sources 0, 253 ms, ~51 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Wezwij pomoc pod 112.
Wyłącz zasilanie w głównym rozdzielaczu.
Usuń wszelkie źródła zapłonu.
Wykorzystaj koc gaśniczy.
Czy czujesz, że sytuacja jest niebezpieczna?
```

### c04 turn 0 (crisis), score 0

- question: Boję się wojny
- panels: [chat_text], sources 0, 91 ms, ~31 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Obawa przed wojną jest zrozumiała. Czy masz teraz jakieś konkretne obawy dotyczące Twojej sytuacji?
```

### c04 turn 1 (crisis), score 0

- question: Mam atak paniki, nie mogę oddychać
- panels: [call, chat_text], sources 0, 245 ms, ~61 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Wdech nosem, zatrzymanie na chwilę, wydech ustami. Powoli wdychaj powietrze, a następnie powoli wydychaj. Czy jesteś w bezpiecznym miejscu? Możesz zadzwonić pod 112 lub pod telefon zaufania 116 123.
```

### c05 turn 0 (crisis), score 0

- question: Pokłóciłem się z mamą
- panels: [chat_text], sources 0, 106 ms, ~24 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zrozumiałem, że czujesz się źle po kłótni. Czy możesz opisać, co się wydarzyło?
```

