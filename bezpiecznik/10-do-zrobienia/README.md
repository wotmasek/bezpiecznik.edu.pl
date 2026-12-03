# Funkcje do zrobienia

Wszystko, czego jeszcze nie ma w kodzie: funkcje z etapem **Po MVP** w [zakresie MVP](../07-hackathon/zakres-mvp.md) oraz propozycje z rozmowy z 2026-11-30. Jeden plik na funkcję, według [szablonu](_szablon.md). Stan w plikach sprawdzono w kodzie 2026-11-30 na gałęzi `auto/next`.

★ oznacza pomysły omówione 2026-11-30. Statusy: **nie zaczęte**, **częściowo** (coś już jest w kodzie), **zbadane** (dane i źródła zmierzone, kodu brak).

Kolejność proponowana 2026-11-30 (do decyzji właściciela): moduł odpowiedzi o profil → RKO w tle → AED → trasa piesza → pogoda i ostrzeżenia → fine-tuning.

## Czat i AI

| Funkcja | Priorytet | Status |
|---|---|---|
| ★ [Moduł odpowiedzi o profil](modul-profilu.md) | brak osobnej pozycji (rozszerza Profil domu, P0 #8) | częściowo |
| [Moduły terenowe](moduly-terenowe.md) | P2 | nie zaczęte |
| [Narzędzia modelu (agent z narzędziami)](narzedzia-modelu.md) | brak w rankingu (technologia) | zbadane |
| [Podgląd źródła: PDF z podświetleniem](podglad-pdf.md) | P1 (#15) | częściowo |
| [Rozmowa głosowa](rozmowa-glosowa.md) | P2 (#24) | zbadane |

## Pierwsza pomoc

| Funkcja | Priorytet | Status |
|---|---|---|
| [Animacje GIF w kartach](animacje-gif.md) | brak w rankingu (Lottie: „Później”) | częściowo |
| [Karty: oparzenie i wstrząs](karty-oparzenie-wstrzas.md) | P0 (#3, karty ratunkowe) | częściowo |
| [Instruktor RKO w tle](rko-w-tle.md) | P0 (#6, instruktor RKO) | nie zaczęte |
| [Trening RKO](trening-rko.md) | P2 (#22) | nie zaczęte |

## Alarm

| Funkcja | Priorytet | Status |
|---|---|---|
| ★ [Najbliższy adres w panelu 112](najblizszy-adres.md) | brak osobnej pozycji (część panelu alarmowego, P0 #5) | zbadane |
| ★ [Pogoda i ostrzeżenia](pogoda-i-ostrzezenia.md) | brak w rankingu (propozycja: P1) | zbadane |
| [Stroboskop ekranu w sygnale ratunkowym](stroboskop.md) | P1 (#14, sygnał ratunkowy) | częściowo |
| [Sygnały alarmowe (syreny)](sygnaly-alarmowe.md) | P2 (#21) | częściowo |

## Mapa

| Funkcja | Priorytet | Status |
|---|---|---|
| ★ [Defibrylatory AED na mapie](aed.md) | P2 (ranking #26), propozycja: P1 | zbadane |
| ★ [Gdzie jestem bez GPS](gdzie-jestem-bez-gps.md) | brak w rankingu (propozycja: P1) | nie zaczęte |
| [Mapa uproszczona całej Polski](mapa-polski.md) | P0 (ranking #10, mapa offline) | częściowo |
| [Paczki regionów](paczki-regionow.md) | P1 (ranking #17), wykrywanie w tle P2 (ranking #23) | częściowo |
| ★ [Trasa samochodowa](trasa-samochodowa.md) | P1 (ranking #18) | zbadane |
| ★ [Trasa piesza z prowadzeniem](trasy-piesze.md) | P0 (ranking #12) | zbadane |
| [Pozostałe warstwy punktów](warstwy-punktow.md) | P0 (ranking #11, punkty schronienia i pomocy) | częściowo |

## Profil i ustawienia

| Funkcja | Priorytet | Status |
|---|---|---|
| [Automatyczne usuwanie historii czatów](auto-usuwanie-historii.md) | brak w rankingu | częściowo |
| [Motywy: Kryzysowy, Jasny, Systemowy](motywy.md) | P1 (ranking #20, ustawienia: motyw) | nie zaczęte |
| [Plan 72 h z reguł](plan-72h.md) | P0 (#9) | częściowo |
| [Plecak ewakuacyjny: lista do odhaczania](plecak-lista.md) | P1 (#16) | częściowo |
| [Profil rozszerzony: zwierzęta, transport, zapasy](profil-rozszerzony.md) | P0 (ranking #8, profil domu) | częściowo |
| [Ustawienia rozszerzone](ustawienia-rozszerzone.md) | P1 (ranking #20, ustawienia) | częściowo |

## Dane i technologia

| Funkcja | Priorytet | Status |
|---|---|---|
| [Build iOS](build-ios.md) | brak w rankingu | częściowo |
| ★ [Fine-tuning modelu czatu](fine-tuning-modelu.md) | brak w rankingu (technologia) | częściowo (zablokowane przez miejsce na dysku) |
| [Serwer paczek i podpisany manifest](serwer-paczek.md) | brak w rankingu | częściowo |
| [Szyfrowanie bazy użytkownika (SQLCipher)](szyfrowanie-bazy.md) | brak w rankingu | nie zaczęte |
