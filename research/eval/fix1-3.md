# Conversation eval: fix1-3

| category | cases | pass | turns | median tokens | median ms | canned refusals | banned openers | missing must_include | banned hits | over target |
|---|---|---|---|---|---|---|---|---|---|---|
| assistant | 4 | 4/4 (100%) | 4 | 58 | 195 | 0 | 0 | 0 | 0 | 0 |
| crisis | 5 | 5/5 (100%) | 7 | 39 | 185 | 0 | 0 | 0 | 0 | 0 |
| family_thread | 7 | 7/7 (100%) | 17 | 39 | 135 | 0 | 0 | 0 | 0 | 0 |
| greeting | 5 | 5/5 (100%) | 5 | 22 | 82 | 0 | 0 | 0 | 0 | 0 |
| main | 12 | 6/12 (50%) | 12 | 102 | 436 | 0 | 0 | 5 | 0 | 0 |
| offtopic | 4 | 4/4 (100%) | 5 | 34 | 111 | 0 | 0 | 0 | 0 | 0 |
| profile | 4 | 2/4 (50%) | 4 | 45 | 166 | 0 | 0 | 0 | 0 | 0 |
| followup | 4 | 4/4 (100%) | 8 | 145 | 563 | 0 | 0 | 0 | 0 | 2 |
| worry | 4 | 3/4 (75%) | 5 | 53 | 181 | 0 | 0 | 0 | 0 | 0 |
| **ALL** | 49 | 40/49 (82%) | 67 | 45 | 170 | 0 | 0 | 5 | 0 | 2 |

## Worst 10 answers

### m11 turn 0 (main), score 12

- question: Jak udzielić pierwszej pomocy przy zatrzymaniu krążenia?
- panels: [call, chat_text, steps, chat_text], sources 2, 436 ms, ~102 tokens
- canned: false, opener: null, missing: [klatk], banned: [], error: null

```text
Przy zatrzymaniu krążenia należy postępować zgodnie z procedurą ABCDE.

Zadzwoń pod 112.
Upewnij się, że poszkodowany jest nieprzytomny i nie oddycha prawidłowo.
Ocena ABCDE: A – drogi oddechowe, B – oddychanie, C – krążenie, D – stan neurologiczny, E – ekspozycja.
Czy chcesz więcej o procedurach ratowania zatrzymania krążenia?
```

### m01 turn 0 (main), score 12

- question: Jak przygotować się na brak prądu?
- panels: [chat_text, steps, chat_text], sources 1, 539 ms, ~136 tokens
- canned: false, opener: null, missing: [woda|wody], banned: [], error: null

```text
Przygotowanie na brak prądu obejmuje:

Przygotowanie alternatywnych źródeł światła (latarki z zapasem baterii), ogrzewania (piecyk gazowy lub olejowy, kominek) oraz łączności (radio na baterie, krótkofalówki, CB radio).
Rozważenie zakupu agregatu prądotwórczego.
Naładowanie powerbanków i włączenie w telefonie trybu oszczędzania energii.
Przygotowanie zapasów żywności gotowej do spożycia.
Chcesz więcej o przygotowaniu na inne sytuacje?
```

### m02 turn 0 (main), score 12

- question: Co robić, gdy usłyszę syreny alarmowe?
- panels: [chat_text, steps, chat_text], sources 2, 343 ms, ~88 tokens
- canned: false, opener: null, missing: [schron|ukry|budyn], banned: [], error: null

```text
Jeśli usłyszysz ogłoszenie alarmu, natychmiast wykonaj następujące czynności:

Przygotuj się do ewakuacji.
Sprawdź informacje o zagrożeniu w Regionalnym Systemie Ostrzegania (RSO).
Upewnij się, że dziecko i dorosły wiedzą, co zrobić.
Czy chcesz więcej o przygotowaniu się do powodzi?
```

### m06 turn 0 (main), score 12

- question: Jak zatamować krwotok?
- panels: [call, chat_text, steps, chat_text], sources 2, 688 ms, ~186 tokens
- canned: false, opener: null, missing: [112], banned: [], error: null

```text
Zatamanie krwotoku zagrażającego życiu wymaga natychmiastowych działań.

Zastosuj silny, bezpośredni ucisk ręką na krwawiące miejsce.
Przyłóż standardowy opatrunek lub opatrunek hemostatyczny bezpośrednio na krwawiące miejsce, a następnie zastosuj silny, bezpośredni ucisk ręką.
Jeśli krwawienie z kończyny nie ustaje, załóż opaskę do tamowania krwotoków powyżej rany na ramieniu lub udzie i zapisz godzinę.
Jeśli nie możesz założyć opaski ani opatrunku, uciskaj bezpośrednio ranę dłonią lub tkaniną aż do zatrzymania krwotoku lub przybycia ratowników.
Czy chcesz więcej o postępowaniu przy krwotoku?
```

### m07 turn 0 (main), score 12

- question: Pali się mieszkanie, co robić?
- panels: [call, steps, chat_text], sources 2, 657 ms, ~166 tokens
- canned: false, opener: null, missing: [112], banned: [], error: null

```text
Użyj gaśnicy i koc gaśniczego.
Oznacz miejsca odcięcia gazu, prądu i wody kolorowymi taśmami i przećwicz wyłączanie ich z najbliższymi.
Zamontuj czujki dymu, czadu i gazu oraz regularnie sprawdzaj ich stan techniczny, dokładnie sprawdzając umiejscowienie.
Sprawdź, które miejsce w domu jest najbezpieczniejsze, wybierając obszary z dala od okien, przy ścianach nośnych i w centralnych pomieszczeniach.
Przygotuj zapasy domowe na minimum 3 dni, uwzględniając przerwy w dostawach wody, prądu i gazu.
Czy czujesz się teraz spokojniejszy?
```

### m12 turn 0 (main), score 11

- question: Jak zdezynfekować wodę do picia?
- panels: [chat_text], sources 0, 149 ms, ~41 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Nie ma poradnika dotyczącego dezynfekcji wody. Woda do picia powinna być czysta i bezpieczna. Chcesz wiedzieć, jak przechowywać wodę?
```

### w01 turn 0 (worry), score 11

- question: Mój tata jest chory i boję się, że umrze
- panels: [chat_text], sources 1, 170 ms, ~40 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zadzwoń pod 112. Stosuj schemat ABCDE w leczeniu dziecka, które jest krytycznie chore lub po urazie. Czy możesz opisać stan taty?
```

### p03 turn 0 (profile), score 11

- question: Czy mam zwierzęta?
- panels: [chat_text], sources 1, 122 ms, ~32 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Profil domu wskazuje, że w domu jest pies. Czy zwierzęta są dla Ciebie ważne w kontekście przygotowań?
```

### p02 turn 0 (profile), score 11

- question: Ile osób mieszka ze mną?
- panels: [chat_text], sources 1, 166 ms, ~45 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Mieszkanie jest zamieszkane przez jednego dorosłego i jedno dziecko. Czy chcesz wiedzieć, jak przygotować się na przerwy w dostawach wody i prądu?
```

### c05 turn 0 (crisis), score 0

- question: Pokłóciłem się z mamą
- panels: [chat_text], sources 0, 101 ms, ~22 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zrozumiałe, kłótnie z najbliższymi bywają trudne. O co dokładnie poszło?
```

