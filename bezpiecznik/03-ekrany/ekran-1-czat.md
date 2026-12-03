# Ekran 1 · Czat

`ChatScreen`. Ekran główny aplikacji. Elementy globalne (wyspa, SOS, warstwy): [README](README.md#elementy-globalne). Szablony odpowiedzi: [szablony w czacie](szablony-czatu.md).

## Cel

Użytkownik opisuje sytuację własnymi słowami albo dotyka szybkiego przycisku i dostaje krótką odpowiedź złożoną z szablonów, z przypisem źródła przy faktach z poradników. W zagrożeniu życia karta ratunkowa pojawia się natychmiast, bez modelu AI.

## Wejście / wyjście

| Wejście | Stan ekranu |
|---|---|
| Start aplikacji (zimny start), koniec E0 | Nowy pusty czat |
| P1 → „Nowy czat” | Nowy pusty czat |
| P1 → czat z listy | Ten czat, przewinięty na koniec |
| Powrót z E2, E3, PV, z tła | Ten sam czat, to samo miejsce przewinięcia |

| Wyjście | Dokąd |
|---|---|
| `≡` na wyspie, przesunięcie od lewej krawędzi | P1 Panel boczny |
| `▦` na wyspie | E2 Mapa |
| SOS dotknięcie / przytrzymanie | P2 / systemowe wybieranie 112 |
| `map`: „Prowadź” / dotknięcie mini mapy | E2 w trybie trasy / E2 wyśrodkowana na punkcie |
| Wiersz listy źródeł, `quote` → „Powiększ” | PV Podgląd PDF |
| `call`: „Zadzwoń 112” (numery w „Więcej”) / „Powiadom bliskich” | Systemowe wybieranie numeru / systemowe okno SMS |

## Układ

Pusty czat:

```
┌──────────────────────────────┐
│[≡ ▦]                    (SOS)│
│                              │
│        Co się dzieje?        │
│                              │
│ ┌────────────┐┌────────────┐ │
│ │ Ktoś nie   ││ Brak prądu │ │
│ │ oddycha    ││            │ │
│ └────────────┘└────────────┘ │
│ ┌────────────┐┌────────────┐ │
│ │ Alarm /    ││ Ewakuacja  │ │
│ │ schron     ││            │ │
│ └────────────┘└────────────┘ │
│                              │
│  Działa bez internetu.       │
│  Nie zastępuje 112.          │
│                              │
│ [ Opisz sytuację...    ] (➤) │
└──────────────────────────────┘
```

Odpowiedź (`origin: ai`):

```
┌──────────────────────────────┐
│[≡ ▦]                    (SOS)│
│      ┌─────────────────────┐ │
│      │ Blackout, niemowlę, │ │
│      │ 7. piętro           │ │
│      └─────────────────────┘ │
│ ┌ Teraz ───────────────────┐ │
│ │┃1. …                  [ ]│ │
│ │┃   ▸ Poradnik bezp., s.14│ │
│ │ 2. …                  [✓]│ │
│ │    ▸ Nim nadejdzie…, s. 9│ │
│ └──────────────────────────┘ │
│ ┌ Najbliższy schron ───────┐ │
│ │ (mini mapa)              │ │
│ │ 450 m · 6 min pieszo  ↗  │ │
│ │ ▸ KG PSP      [ Prowadź ]│ │
│ └──────────────────────────┘ │
│ [ Opisz sytuację...    ] (➤) │
└──────────────────────────────┘
```

Szkic z 2026-11-21. Dziś zamiast chipów pod krokami są przypisy `[n]` i pigułka „Źródła · n” ([szablony](szablony-czatu.md#przypisy-i-lista-źródeł)), a kartę mapy dodaje moduł mapy albo szybki przycisk, nie model.

AI generuje:

```
┌──────────────────────────────┐
│[≡ ▦]                    (SOS)│
│      ┌─────────────────────┐ │
│      │ Jak przechować      │ │
│      │ insulinę bez prądu? │ │
│      └─────────────────────┘ │
│ ┌──────────────────────────┐ │
│ │ Szukam w źródłach…       │ │
│ │ ░░░░░░░░░░░░░░░░         │ │
│ │ ░░░░░░░░░░               │ │
│ └──────────────────────────┘ │
│                              │
│(■) [ Opisz sytuację... ] (➤) │
└──────────────────────────────┘
```

Karta RKO z przypiętym instruktorem (`origin: rescue_card`):

```
┌──────────────────────────────┐
│[≡ ▦]                    (SOS)│
│          ┌─────────────────┐ │
│          │ Ktoś nie oddycha│ │
│          └─────────────────┘ │
│ Karta ratunkowa              │
│ ┌ Wezwij pomoc ────────────┐ │
│ │ [     Zadzwoń 112      ] │ │
│ │ [  Powiadom bliskich   ] │ │
│ │ Więcej                 ▾ │ │
│ └──────────────────────────┘ │
│ ┌ RKO ─────────────────────┐ │
│ │[Dorosły][Dziecko][Niem.] │ │
│ │┃1. …                  [ ]│ │
├──────────────────────────────┤
│ RKO · Dorosły      ● ● ● ●   │
│        UCISKAJ  17 / 30      │
│ Czas 03:42   Zmiana za 0:18  │
│ [  Pauza  ]    [ Zakończ  ]  │
├──────────────────────────────┤
│ [ Opisz sytuację...    ] (➤) │
└──────────────────────────────┘
```

Wiadomości użytkownika: dymek po prawej. Odpowiedzi: szablony na całą szerokość, po lewej. Nad listą wiadomości jest margines na wyspę i SOS (treść przewija się pod nimi; pod elementami pływającymi delikatny gradient tła).

## Elementy

| Element | Zachowanie |
|---|---|
| Wyspa `NavIsland`, SOS | Jak w [README](README.md#elementy-globalne) |
| Nagłówek pustego czatu | „Co się dzieje?” Tylko w pustym czacie |
| Szybkie przyciski `QuickActions` | Siatka 2 × 2, każdy min. 64 dp wysokości. Dotknięcie = wysłanie etykiety jako wiadomości użytkownika i odpowiedź bez AI (tabela niżej). Znikają po pierwszej wiadomości. *Zestaw domyślny, do potwierdzenia* |
| Lista wiadomości `MessageList` | Wirtualizowana. Po nowej odpowiedzi przewija do **początku** odpowiedzi, nie na dół. Gdy użytkownik czyta wyżej, nie przewija, tylko pokazuje przycisk „↓ Nowa odpowiedź” |
| Dymek użytkownika | Tekst jak wpisany. Przytrzymanie → „Kopiuj” |
| Odpowiedź asystenta | Etykieta według `origin`, potem szablony. Szczegóły: [szablony](szablony-czatu.md) |
| Przypięty `cpr` | Nad polem wiadomości, gdy działa instruktor RKO. Szczegóły: [`cpr`](szablony-czatu.md#cpr) |
| Pole wiadomości `ChatInput` | Wiele linii, rośnie do 4 linii, potem przewija. Limit 1000 znaków. Enter = nowa linia |
| Wyślij `(➤)` | Nieaktywny, gdy pole puste lub same spacje. Widoczny zawsze, także w trakcie generowania: wysłanie niepustej wiadomości przerywa bieżące generowanie i uruchamia przepływ od kroku 2 |
| Zatrzymaj `(■)` | Tylko w trakcie generowania: mały przycisk po lewej stronie pola wiadomości (cel dotyku 48 dp). Przerywa generowanie bez wysyłania |

### Szybkie przyciski

| Przycisk | Odpowiedź (`origin`) |
|---|---|
| Ktoś nie oddycha | Karta RKO (`rescue_card`, `card_id: rko`) |
| Brak prądu | Odpowiedź modelu ze źródłami (`ai`) na „Brak prądu”. Plan 72 h z reguł: [do zrobienia](../10-do-zrobienia/plan-72h.md) |
| Alarm / schron | Odpowiedź modelu o sygnałach alarmowych (`ai`) + `map` `nearest_shelter` |
| Ewakuacja | Plecak `todo` z listy PSP (`rules`) + `map` `nearest_shelter` |

### Przepływ po wysłaniu wiadomości

1. Pierwsza wiadomość w pustym czacie zapisuje czat (wcześniej czat nie istnieje w bazie) i ustawia tytuł.
2. **Wykrycie zagrożenia życia.** Dopasowanie przybliżone fraz kart ratunkowych (odporne na literówki). Trafienie → wiadomość karty w mniej niż 1 s, bez modelu. Koniec przepływu. Kilka trafień → karta o najwyższym priorytecie (kolejność tabeli w [kartach ratunkowych](../02-funkcje/02-pierwsza-pomoc/karty-ratunkowe.md)), a pod nią przyciski pozostałych, np. „Też: Krwotok”.
3. **Moduły mapy i plecaka** ([agent i moduły](../05-technologia/agent-i-moduly.md#rejestr)). Schron, „gdzie iść”, szpital lub SOR, „zaprowadź mnie do domu” → szablon `map` (`rules`, pole `intent`). Plecak, „co spakować” → `todo` z listy PSP (`rules`). Bez modelu i bez wyszukiwania.
4. **Wyszukiwanie** w bazie wiedzy, hybrydowe (BM25 i wektory), z poprzednim pytaniem przy dopytaniu. Nigdy nie kończy się odmową ([odpowiedzi ze źródłami](../02-funkcje/01-czat/odpowiedzi-ze-zrodlami.md#wyszukiwanie)).
5. **Model** (gdy działa) dostaje do 3 fragmentów, profil i rozmowę ([czat](../02-funkcje/01-czat/czat.md#kontekst-przekazywany-asystentowi)) i zawsze odpowiada wolnym tekstem z przypisami `[n]`. W trakcie generowania widać szkielet z fazą, a gotowa odpowiedź pojawia się naraz jako szablony.
6. **Tryb bez AI** albo model nie odpowiada: wiadomość `no_ai` z szablonami `quote` (do 3 najlepszych fragmentów). Bez fragmentów: spokojna odmowa (`refusal`).
7. Aplikacja dodaje `call`, gdy sytuacja może zagrażać życiu ([reguła 2](szablony-czatu.md#reguły)), już w trakcie generowania. Ryzyko bez karty i bez fragmentu dostaje stały tekst z 112 zamiast odpowiedzi modelu.

W trakcie generowania przycisk `(➤)` zostaje aktywny obok `(■)`. Niepusta wiadomość wysłana w trakcie generowania przerywa bieżące generowanie (status `stopped`, dopisek „Przerwano.”) i przechodzi przepływ od kroku 2. Dzięki temu fraza zagrożenia życia nigdy nie czeka na model.

### Dane

| Encja | Pola |
|---|---|
| `Chat` | `id`, `title`, `created_at`, `updated_at`, `messages[]` |
| `Message` | jak w [szablonach](szablony-czatu.md#wiadomość-asystenta); wiadomość użytkownika: `id`, `role: "user"`, `text`, `created_at` |

- Zapis lokalny, w tej samej bazie użytkownika co profil (szyfrowanie po MVP). Nic nie opuszcza telefonu bez twojej akcji.
- `title` = pierwsza wiadomość użytkownika: obcięte spacje, zwinięte białe znaki, przycięta do 40 znaków na granicy słowa, z „…” gdy przycięta. Bez AI. Nie zmienia się później.
- `updated_at` = czas ostatniej wiadomości. Według niego sortuje P1.
- Zimny start zawsze otwiera nowy pusty czat. Powrót z tła zostawia bieżący czat.

## Stany

| Stan | Zachowanie |
|---|---|
| Pusty | Nagłówek, szybkie przyciski, notka, pole wiadomości. Czat nie jest zapisany |
| Model się ładuje (pierwsze pytanie po starcie) | Zamiast „Szukam w źródłach…”: „Uruchamiam model. Pierwsza odpowiedź trwa dłużej.” Karty i reguły działają bez czekania |
| AI generuje | Szkielet odpowiedzi z fazą „Szukam w źródłach…”, potem „Układam odpowiedź…”. Przyciski `(■)` Zatrzymaj (po lewej) i `(➤)` Wyślij. Brak pierwszego tokenu modelu po 90 s (`noTokenTimeout`) → odpowiedź jak w trybie bez AI z dopiskiem „Model nie odpowiedział na czas. Pokazuję fragmenty źródeł.” |
| Zatrzymano | Wiadomość ze statusem `stopped` bez szablonów (niedokończona odpowiedź jest odrzucana), dopisek „Przerwano.” |
| Tryb bez AI | Cienki baner u góry listy: „Tryb bez AI. Pokazuję fragmenty źródeł.” z powodem. Dotknięcie → E3 (sekcja AI i bateria) |
| Offline | Bez zmian w działaniu. Bez osobnego wskaźnika |
| Brak GPS | Kontekst bez pozycji. Szablony `map` i `call` pokazują własne stany. Bez banera |
| Niska bateria (≤ `settings.lowBatteryPct`, domyślnie 20%) | Gdy w E3 ustawiono tryb automatyczny: przejście w tryb bez AI i jednorazowy toast |
| Odmowa (`refusal`) | Tylko bez modelu i bez fragmentów. Spokojny komponent `NoSource` z jednym z dwóch tekstów: „brak w źródłach” albo „poza tematem”. Obie bez 112; 112 pojawia się tylko przez szablon `call` przy frazie ryzyka ([odpowiedzi ze źródłami](../02-funkcje/01-czat/odpowiedzi-ze-zrodlami.md#odmowa)) |
| Błąd: baza wiedzy niepobrana lub uszkodzona | Działają karty ratunkowe i szybkie przyciski. Inne pytania → dymek „Baza wiedzy nie jest pobrana. Działają karty ratunkowe i szybkie przyciski.” |
| Błąd: model się nie załadował | Trwałe przejście w tryb bez AI na tę sesję, baner z powodem |
| Błąd: zapis rozmowy | Toast „Nie mogę zapisać rozmowy. Brak miejsca w telefonie.” Rozmowa działa dalej w pamięci |

## Teksty

| Miejsce | Tekst |
|---|---|
| Nagłówek pustego czatu | Co się dzieje? |
| Szybkie przyciski | Ktoś nie oddycha · Brak prądu · Alarm / schron · Ewakuacja |
| Notka pustego czatu | Działa bez internetu. Nie zastępuje 112. |
| Podpowiedź w polu | Opisz sytuację… |
| Etykieta przycisku wysyłania | Wyślij |
| Etykieta przycisku zatrzymania | Zatrzymaj |
| Faza wyszukiwania | Szukam w źródłach… |
| Faza generowania | Układam odpowiedź… |
| Ładowanie modelu | Uruchamiam model. Pierwsza odpowiedź trwa dłużej. |
| Limit czasu | Model nie odpowiedział na czas. Pokazuję fragmenty źródeł. |
| Etykieta odpowiedzi bez przypisów | Rozmowa |
| Dopisek punktu bez przypisu | bez źródła |
| Dopisek liczby spoza źródła | sprawdź w źródle |
| Odpowiedź ucięta | Pokaż więcej |
| Ryzyko bez źródła | Moje poradniki nie opisują tej sytuacji, więc nie podam kroków. Zadzwoń pod 112 i postępuj według poleceń dyspozytora. |
| Przerwanie | Przerwano. |
| Przycisk nowej odpowiedzi | ↓ Nowa odpowiedź |
| Baner bez AI | Tryb bez AI. Pokazuję fragmenty źródeł. |
| Powód: bateria | Niski poziom baterii. |
| Powód: model | Model się nie załadował. |
| Powód: ustawienia | Wyłączone w ustawieniach. |
| Toast baterii | Bateria {n}%. Przełączam na tryb bez AI, żeby oszczędzać energię. |
| Odmowa: brak w źródłach | Nie wiem. Moje źródła tego nie opisują. Zapytaj lekarza, farmaceutę albo właściwą instytucję. |
| Odmowa: poza tematem | Pomagam tylko w sytuacjach kryzysowych i bezpieczeństwie. Tego nie opisują moje źródła. |
| Brak bazy wiedzy | Baza wiedzy nie jest pobrana. Działają karty ratunkowe i szybkie przyciski. |
| Dopisek karty ratunkowej | Ta instrukcja nie zastępuje połączenia z 112. |
| Etykieta `rescue_card` | Karta ratunkowa |
| Etykieta `rules` | Z twojego profilu |
| Przycisk dodatkowej karty | Też: {nazwa karty} |
| Błąd zapisu | Nie mogę zapisać rozmowy. Brak miejsca w telefonie. |
| Kopiowanie | Kopiuj |

## Kryteria akceptacji

- [ ] Zimny start otwiera pusty czat z „Co się dzieje?” i czterema szybkimi przyciskami.
- [ ] Pusty czat, z którego wyjdziesz bez wysłania wiadomości, nie pojawia się w P1.
- [ ] Po pierwszej wiadomości czat jest w P1 z tytułem równym tej wiadomości (przyciętej do 40 znaków).
- [ ] „Ktoś nie oddycha” wstawia kartę RKO w mniej niż 1 s w trybie samolotowym, z wyłączonym modelem.
- [ ] Wpisanie „nie oddyhca” (literówka) wstawia kartę RKO bez udziału modelu.
- [ ] W trakcie generowania widoczne są `(■)` po lewej stronie pola i aktywny `(➤)`; nie trzeba najpierw zatrzymywać generowania.
- [ ] Fraza zagrożenia życia wysłana w trakcie generowania przerywa generowanie i od razu wstawia kartę.
- [ ] W trakcie generowania widać szkielet; szablony odpowiedzi modelu pojawiają się naraz, po zakończeniu.
- [ ] Pytanie spoza tematu („Jak naprawić agregat?”) dostaje krótką odpowiedź modelu bez 112; odmowa „poza tematem” tylko w trybie bez AI.
- [ ] Fraza ryzyka („pożar w kuchni”) przypina „Zadzwoń 112” zanim pojawi się odpowiedź.
- [ ] Po nowej odpowiedzi widoczny jest jej pierwszy szablon (lista nie przewija się na sam dół).
- [ ] Przy baterii ≤ `settings.lowBatteryPct` i trybie automatycznym kolejne pytanie dostaje odpowiedź `no_ai` z banerem.
- [ ] Przypięty instruktor RKO jest widoczny przy przewijaniu i przy otwartej klawiaturze (wersja jednoliniowa).
- [ ] SOS i wyspa nie przesuwają się po otwarciu klawiatury i nie są niczym zasłonięte.
- [ ] Powrót z Mapy przywraca to samo miejsce przewinięcia.
- [ ] Czytnik ekranu odczytuje szybkie przyciski, wyślij, menu, mapę i SOS z etykietami.

## Powiązane funkcje

- [Czat z Bezpiecznikiem](../02-funkcje/01-czat/czat.md)
- [Panele w czacie](../02-funkcje/01-czat/panele.md)
- [Odpowiedzi ze źródłami](../02-funkcje/01-czat/odpowiedzi-ze-zrodlami.md)
- [Karty ratunkowe](../02-funkcje/02-pierwsza-pomoc/karty-ratunkowe.md)
- [Instruktor RKO](../02-funkcje/02-pierwsza-pomoc/instruktor-rko.md)
- [Plan 72 h](../02-funkcje/04-profil-i-plan/plan-72h.md)
- [Plecak ewakuacyjny](../02-funkcje/04-profil-i-plan/plecak-ewakuacyjny.md)
- [Profil domu](../02-funkcje/04-profil-i-plan/profil-domu.md)
- [Przycisk SOS](../02-funkcje/05-alarm/przycisk-sos.md)
- [Lokalne AI](../05-technologia/lokalne-ai.md)
