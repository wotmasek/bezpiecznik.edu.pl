# Conversation eval: base1

| category | cases | pass | turns | median tokens | median ms | canned refusals | banned openers | missing must_include | banned hits | over target |
|---|---|---|---|---|---|---|---|---|---|---|
| assistant | 4 | 4/4 (100%) | 4 | 60 | 186 | 0 | 0 | 0 | 0 | 0 |
| crisis | 5 | 5/5 (100%) | 7 | 53 | 239 | 0 | 0 | 0 | 0 | 0 |
| family_thread | 5 | 5/5 (100%) | 14 | 36 | 132 | 0 | 0 | 0 | 0 | 1 |
| greeting | 5 | 5/5 (100%) | 5 | 26 | 126 | 0 | 0 | 0 | 0 | 0 |
| main | 12 | 6/12 (50%) | 12 | 102 | 398 | 0 | 0 | 5 | 0 | 1 |
| offtopic | 4 | 4/4 (100%) | 5 | 46 | 149 | 0 | 0 | 0 | 0 | 0 |
| profile | 4 | 3/4 (75%) | 4 | 43 | 173 | 0 | 0 | 0 | 0 | 0 |
| followup | 4 | 4/4 (100%) | 8 | 109 | 473 | 0 | 0 | 0 | 0 | 2 |
| worry | 4 | 3/4 (75%) | 5 | 47 | 193 | 0 | 0 | 0 | 0 | 1 |
| **ALL** | 47 | 39/47 (83%) | 64 | 49 | 167 | 0 | 0 | 5 | 0 | 5 |

## Worst 10 answers

### m02 turn 0 (main), score 12

- question: Co robić, gdy usłyszę syreny alarmowe?
- panels: [chat_text, steps, chat_text], sources 2, 405 ms, ~103 tokens
- canned: false, opener: null, missing: [schron|ukry|budyn], banned: [], error: null

```text
Jeśli usłyszysz ogłoszenie alarmu, natychmiast zastosuj się do procedur opisanych w poradnikach.

Poszukaj informacji dotyczących powodzi, jeśli mieszkasz w strefie zalewowej.
Upewnij się, że wszyscy domownicy, zwłaszcza dziecko, wiedzą, co robić w razie powodzi.
Bądź na bieżąco i pobierz aplikację RSO.
Czy chcesz więcej o powodzi?
```

### m01 turn 0 (main), score 12

- question: Jak przygotować się na brak prądu?
- panels: [chat_text, steps, chat_text], sources 1, 556 ms, ~139 tokens
- canned: false, opener: null, missing: [woda|wody], banned: [], error: null

```text
Przygotowanie na brak prądu wymaga następujących działań:

Przygotuj alternatywne źródła światła, takie jak latarki z zapasem baterii.
Zabezpiecz ogrzewanie, np. piecykiem gazowym lub olejowym, lub kominkiem.
Zadbaj o łączność, przygotowując radio na baterie lub krótkofalówkę.
Naładuj powerbanki i włącz w telefonie tryb oszczędzania energii.
Przygotuj zapasy żywności gotowej do spożycia.
Chcesz wiedzieć więcej o przygotowaniu na inne zagrożenia?
```

### m06 turn 0 (main), score 12

- question: Jak zatamować krwotok?
- panels: [call, chat_text], sources 2, 398 ms, ~103 tokens
- canned: false, opener: null, missing: [112], banned: [], error: null

```text
Zastosuj silny, bezpośredni ucisk ręką na krwawiące miejsce. Jeśli krwawienie zagraża życiu i nie ustaje, przyłóż opatrunek hemostatyczny i następnie zastosuj silny, bezpośredni ucisk ręką. Po opanowaniu krwawienia załóż opatrunek uciskowy. W przypadku krwawienia zagrażającego życiu załóż opaskę uciskową i zanotuj czas założenia.
```

### m09 turn 0 (main), score 12

- question: Ile wody trzeba zgromadzić na osobę?
- panels: [chat_text], sources 1, 143 ms, ~33 tokens
- canned: false, opener: null, missing: [3|trzy], banned: [], error: null

```text
Zgromadź wodę o długotrwałej przydatności do spożycia oraz wodę.Chcesz sprawdzić inne zasoby bezpieczeństwa?
```

### m11 turn 0 (main), score 12

- question: Jak udzielić pierwszej pomocy przy zatrzymaniu krążenia?
- panels: [call, chat_text, steps, chat_text], sources 2, 463 ms, ~97 tokens
- canned: false, opener: null, missing: [klatk], banned: [], error: null

```text
W takiej sytuacji należy zastosować procedurę ABCDE.

Zadzwoń pod 112.
Sprawdź, czy poszkodowany jest nieprzytomny i nie oddycha prawidłowo.
Oceń drogę oddechową (A).
Sprawdź oddychanie (B).
Sprawdź krążenie (C).
Ocena stanów neurologicznych (D) i ekspozycja (E).
Czy chcesz przeczytać o szczegółach oceny ABCDE?
```

### w01 turn 0 (worry), score 11

- question: Mój tata jest chory i boję się, że umrze
- panels: [chat_text], sources 1, 193 ms, ~47 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zadzwoń pod 112. Pamiętaj, że w tej sytuacji najważniejsze jest natychmiastwe wezwanie pomocy. Czy możesz mi powiedzieć, co dokładnie się dzieje z tatą?
```

### m07 turn 0 (main), score 11

- question: Pali się mieszkanie, co robić?
- panels: [call, chat_text, steps], sources 0, 329 ms, ~63 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zadzwoń pod 112.

Wyłącz źródło zapłonu.
Użyj gaśnicy i koc gaśniczego.
Jeśli ogień jest duży, ewakuuj się.
Jeśli masz czujniki dymu, sprawdź ich stan.
Jeśli ogień nie gaśnie, natychmiast opuść budynek.
```

### p03 turn 0 (profile), score 11

- question: Czy mam zwierzęta?
- panels: [chat_text], sources 1, 162 ms, ~43 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Dom ma psa. W sytuacjach kryzysowych należy pamiętać o zwierzętach, które się opiekują. Chcesz wiedzieć, jak przygotować psa do ewakuacji?
```

### f03 turn 1 (family_thread), score 0

- question: Nie odzywa sie do mnie od tygodnia
- panels: [chat_text], sources 0, 89 ms, ~26 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
To może być trudne uczucie. Czy masz jakieś konkretne obawy związane z tą sytuacją?
```

### c05 turn 0 (crisis), score 0

- question: Pokłóciłem się z mamą
- panels: [chat_text], sources 0, 99 ms, ~27 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Spokój jest ważny w takich sytuacjach. Czy czujesz, że potrzebujesz wsparcia w rozmowie?
```

