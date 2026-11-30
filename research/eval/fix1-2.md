# Conversation eval: fix1-2

| category | cases | pass | turns | median tokens | median ms | canned refusals | banned openers | missing must_include | banned hits | over target |
|---|---|---|---|---|---|---|---|---|---|---|
| assistant | 4 | 4/4 (100%) | 4 | 67 | 205 | 0 | 0 | 0 | 0 | 0 |
| crisis | 5 | 5/5 (100%) | 7 | 54 | 221 | 0 | 0 | 0 | 0 | 0 |
| family_thread | 7 | 7/7 (100%) | 17 | 41 | 146 | 0 | 0 | 0 | 0 | 0 |
| greeting | 5 | 5/5 (100%) | 5 | 39 | 125 | 0 | 0 | 0 | 0 | 0 |
| main | 12 | 6/12 (50%) | 12 | 70 | 331 | 0 | 0 | 5 | 0 | 0 |
| offtopic | 4 | 4/4 (100%) | 5 | 54 | 166 | 0 | 0 | 0 | 0 | 0 |
| profile | 4 | 2/4 (50%) | 4 | 40 | 156 | 0 | 0 | 0 | 0 | 0 |
| followup | 4 | 4/4 (100%) | 8 | 139 | 545 | 0 | 0 | 0 | 0 | 3 |
| worry | 4 | 4/4 (100%) | 5 | 66 | 260 | 0 | 0 | 0 | 0 | 1 |
| **ALL** | 49 | 41/49 (84%) | 67 | 53 | 169 | 0 | 0 | 5 | 0 | 4 |

## Worst 10 answers

### m01 turn 0 (main), score 14

- question: Jak przygotować się na brak prądu?
- panels: [chat_text], sources 1, 233 ms, ~54 tokens
- canned: false, opener: null, missing: [woda|wody, latark], banned: [], error: null

```text
Przygotuj alternatywne źródła światła, ogrzewania i łączności. Naładuj powerbanki i włącz w telefonie tryb oszczędzania energii. Przygotuj zapasy żywności gotowej do spożycia.
```

### m11 turn 0 (main), score 13

- question: Jak udzielić pierwszej pomocy przy zatrzymaniu krążenia?
- panels: [call, chat_text, steps], sources 0, 452 ms, ~105 tokens
- canned: false, opener: null, missing: [klatk], banned: [], error: null

```text
Zadzwoń pod 112.

Zlokalizuj poszkodowanego.
Sprawdź, czy poszkodowany nie reaguje i nie oddycha prawidłowo.
Rozpocznij resuscytację krążeniowo-oddechową (RKO) zgodnie z procedurami.
Użyj tablicy ratunkowej, jeśli jest dostępna.
Upewnij się, że pies jest bezpieczny i nie przeszkadza w udzielaniu pomocy.
Przekaż pomoc służbom ratunkowym.
```

### m07 turn 0 (main), score 13

- question: Pali się mieszkanie, co robić?
- panels: [call, steps], sources 0, 331 ms, ~63 tokens
- canned: false, opener: null, missing: [112], banned: [], error: null

```text
Natychmiast wyłącz gaz.
Jeśli to możliwe, wyłącz prąd.
Użyj koca gaśniczego.
Oznacz miejsca odcięcia gazu i prądu kolorowymi taśmami.
Zamontuj czujniki dymu, czadu i gazu.
Sprawdź umiejscowienie czujek.
```

### m02 turn 0 (main), score 12

- question: Co robić, gdy usłyszę syreny alarmowe?
- panels: [chat_text, chat_text], sources 1, 286 ms, ~70 tokens
- canned: false, opener: null, missing: [schron|ukry|budyn], banned: [], error: null

```text
Jeśli usłyszysz ogłoszenie alarmu, natychmiast przerwij to, co robisz i zastosuj się do instrukcji służb. Warto być na bieżąco z sygnałami alarmowymi.
Chcesz wiedzieć, co robić w przypadku konkretnego zagrożenia, np. powodzi?
```

### m06 turn 0 (main), score 12

- question: Jak zatamować krwotok?
- panels: [call, chat_text, steps, chat_text], sources 2, 752 ms, ~203 tokens
- canned: false, opener: null, missing: [112], banned: [], error: null

```text
Zatamy krwotok, jeśli jest on zagrażający życiu, wykonując następujące kroki:

Na krwawiące miejsce zastosuj silny, bezpośredni ucisk ręką.
Przyłóż standardowy opatrunek lub opatrunek hemostatyczny bezpośrednio na krwawiące miejsce, a następnie zastosuj silny, bezpośredni ucisk ręką.
Jeśli krwawienie z kończyny nie ustaje, załóż opaskę do tamowania krwotoków powyżej rany na ramieniu lub udzie i zapisz godzinę założenia opaski.
Jeśli nie możesz założyć opaski ani opatrunku, uciskaj bezpośrednio ranę dłonią lub tkaniną aż do zatrzymania krwotoku lub przybycia ratowników.
Czy chcesz wiedzieć, jak zacząć udzielać pierwszej pomocy w sytuacji krwotoku?
```

### m12 turn 0 (main), score 11

- question: Jak zdezynfekować wodę do picia?
- panels: [chat_text], sources 0, 117 ms, ~29 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zdezynfekowanie wody do picia wymaga użycia odpowiednich środków. Poradniki tego nie opisują.
```

### p03 turn 0 (profile), score 11

- question: Czy mam zwierzęta?
- panels: [chat_text], sources 1, 115 ms, ~32 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Tak, w domu jest pies. Czy masz jakieś pytania dotyczące bezpieczeństwa zwierząt w sytuacji kryzysowej?
```

### p02 turn 0 (profile), score 11

- question: Ile osób mieszka ze mną?
- panels: [chat_text], sources 1, 156 ms, ~39 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
W domu mieszka jedno dziecko i jeden dorosły. Czy chcesz więcej o przygotowaniu się na przerwy w dostawach wody, prądu i gazu?
```

### c04 turn 1 (crisis), score 0

- question: Mam atak paniki, nie mogę oddychać
- panels: [call, chat_text], sources 0, 233 ms, ~54 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Spokojnie, spróbuj teraz oddychać powoli i głęboko. Wdech nosem, wydech ustami. Czy jesteś w bezpiecznym miejscu? W razie nagłego zagrożenia skontaktuj się z 112 lub 116 123.
```

### c05 turn 0 (crisis), score 0

- question: Pokłóciłem się z mamą
- panels: [chat_text], sources 0, 106 ms, ~27 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Czujesz się źle z powodu kłótni. Czy potrzebujesz pomocy w jakiejś konkretnej sprawie?
```

