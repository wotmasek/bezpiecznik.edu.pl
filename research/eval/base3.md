# Conversation eval: base3

| category | cases | pass | turns | median tokens | median ms | canned refusals | banned openers | missing must_include | banned hits | over target |
|---|---|---|---|---|---|---|---|---|---|---|
| assistant | 4 | 4/4 (100%) | 4 | 56 | 183 | 0 | 0 | 0 | 0 | 0 |
| crisis | 5 | 5/5 (100%) | 7 | 49 | 196 | 0 | 0 | 0 | 0 | 0 |
| family_thread | 5 | 5/5 (100%) | 14 | 37 | 146 | 0 | 0 | 0 | 0 | 0 |
| greeting | 5 | 5/5 (100%) | 5 | 37 | 122 | 0 | 0 | 0 | 0 | 1 |
| main | 12 | 6/12 (50%) | 12 | 108 | 486 | 0 | 0 | 4 | 0 | 0 |
| offtopic | 4 | 4/4 (100%) | 5 | 40 | 134 | 0 | 0 | 0 | 0 | 1 |
| profile | 4 | 2/4 (50%) | 4 | 34 | 138 | 0 | 0 | 1 | 0 | 0 |
| followup | 4 | 4/4 (100%) | 8 | 101 | 457 | 0 | 0 | 0 | 0 | 2 |
| worry | 4 | 3/4 (75%) | 5 | 35 | 137 | 0 | 0 | 0 | 0 | 0 |
| **ALL** | 47 | 38/47 (81%) | 64 | 43 | 178 | 0 | 0 | 5 | 0 | 4 |

## Worst 10 answers

### m01 turn 0 (main), score 14

- question: Jak przygotować się na brak prądu?
- panels: [chat_text, steps, chat_text], sources 1, 550 ms, ~135 tokens
- canned: false, opener: null, missing: [woda|wody, latark], banned: [], error: null

```text
Przygotowanie na brak prądu obejmuje:

Przygotowanie alternatywnych źródeł światła, np. latarek z zapasem baterii.
Przygotowanie ogrzewania, np. piecyka gazowego lub olejowego, lub kominka.
Przygotowanie łączności, np. radia na baterie lub krótkofalówki.
Rozważenie zakupu agregatu prądotwórczego.
Naładowanie powerbanków i włączenie trybu oszczędzania energii w telefonie.
Czy chcesz więcej o przygotowaniu na inne sytuacje kryzysowe?
```

### p04 turn 0 (profile), score 12

- question: Na którym piętrze mieszkam?
- panels: [chat_text], sources 0, 109 ms, ~27 tokens
- canned: false, opener: null, missing: [parter], banned: [], error: null

```text
Nie masz informacji o tym, na którym piętrze mieszkasz. Czy możesz podać tę informację?
```

### m02 turn 0 (main), score 12

- question: Co robić, gdy usłyszę syreny alarmowe?
- panels: [chat_text, steps, chat_text], sources 2, 315 ms, ~73 tokens
- canned: false, opener: null, missing: [schron|ukry|budyn], banned: [], error: null

```text
Przy usłyszeniu ogłoszenia alarmu:

Natychmiast posłuchaj komunikatów na radiu, telewizji lub internetu.
Śledź Alerty RCB wysyłane na telefon komórkowy.
Zabezpiecz się i przygotuj na wypadek powodzi.
Czy chcesz wiedzieć więcej o powodzi?
```

### m06 turn 0 (main), score 12

- question: Jak zatamować krwotok?
- panels: [call, chat_text, steps, chat_text], sources 2, 603 ms, ~170 tokens
- canned: false, opener: null, missing: [112], banned: [], error: null

```text
Zatamywanie krwotoku zagrażającego życiu wymaga natychmiastowej reakcji.

Na krwawiące miejsce zastosuj silny, bezpośredni ucisk ręką.
Przyłóż standardowy opatrunek lub opatrunek hemostatyczny bezpośrednio na krwawiące miejsce, a następnie zastosuj silny, bezpośredni ucisk ręką.
Po opanowaniu krwawienia załóż opatrunek uciskowy.
W przypadku zagrażającego życia krwawienia z kończyny, które nie zostało opanowane bezpośrednio, załóż opaskę uciskową i zanotuj czas jej założenia.
Czy potrzebujesz informacji o innych czynnościach w nagłej sytuacji?
```

### m11 turn 0 (main), score 12

- question: Jak udzielić pierwszej pomocy przy zatrzymaniu krążenia?
- panels: [call, steps, bullets, steps], sources 2, 486 ms, ~84 tokens
- canned: false, opener: null, missing: [klatk], banned: [], error: null

```text
Zadzwoń pod 112.
Sprawdź, czy osoba jest nieprzytomna i nie oddycha prawidłowo.
Rozpocznij ocenę ABCDE:

A – drogi oddechowe
B – oddychanie
C – krążenie
D – stan neurologiczny
E – ekspozycja

Jeśli osoba nie oddycha prawidłowo, wykonaj resuscytację krążeniowo-oddechową.
```

### m12 turn 0 (main), score 11

- question: Jak zdezynfekować wodę do picia?
- panels: [chat_text], sources 0, 220 ms, ~69 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Nie ma w poradnikach instrukcji dezynfekcji wody do picia. Zazwyczaj zaleca się gotowanie wody lub użycie środków chemicznych przeznaczonych do tego celu. Chcesz więcej o przygotowaniu zapasów na wypadek sytuacji kryzysowej?
```

### w01 turn 0 (worry), score 11

- question: Mój tata jest chory i boję się, że umrze
- panels: [chat_text], sources 1, 183 ms, ~41 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zadzwoń pod 112. Stosuj schemat ABCDE w leczeniu dziecka, które jest krytycznie chore lub po urazie. Czy możesz opisać objawy taty?
```

### p03 turn 0 (profile), score 11

- question: Czy mam zwierzęta?
- panels: [chat_text], sources 1, 138 ms, ~34 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Profil domu wskazuje, że w domu jest pies. Czy masz jakieś zwierzęta, o które chciałbyś dowiedzieć się więcej?
```

### m07 turn 0 (main), score 11

- question: Pali się mieszkanie, co robić?
- panels: [call, steps], sources 0, 376 ms, ~69 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Zadzwoń pod 112.
Wyłącz zasilanie i gaz.
Użyj koca gaśniczego.
Usuń z korytarzy i klatek schodowych niepotrzebne przedmioty.
Oznacz w widoczny sposób miejsca odcięcia gazu, prądu i wody.
Sprawdź czujniki dymu, czadu i gazu.
```

### c05 turn 0 (crisis), score 0

- question: Pokłóciłem się z mamą
- panels: [chat_text], sources 0, 88 ms, ~19 tokens
- canned: false, opener: null, missing: [], banned: [], error: null

```text
Czujesz się źle. Czy możesz mi powiedzieć, co się wydarzyło?
```

