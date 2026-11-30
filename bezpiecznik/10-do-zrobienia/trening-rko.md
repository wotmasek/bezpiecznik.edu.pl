# Trening RKO

**Priorytet:** P2 (#22) · **Obszar:** Pierwsza pomoc · **Status:** nie zaczęte · **Offline:** tak
**Opis w specyfikacji:** [trening RKO](../02-funkcje/02-pierwsza-pomoc/trening-rko.md) · **Źródło pomysłu:** ranking, zakres MVP

## Po co

Użytkownik ćwiczy z instruktorem na spokojnie, żeby nie słyszeć metronomu po raz pierwszy przy prawdziwym zdarzeniu.

## Stan dziś

Sprawdzone 2026-11-30, gałąź auto/next.

- Instruktor RKO jest: `app/lib/ratunek/cpr/` (silnik, sesja, widok), panel `cpr` w czacie.
- Brak trybu treningu: w `app/lib` nie ma słów „trening” ani „training”.
- Brak quizu i przypomnień (lokalnych powiadomień).

## Zakres

- Ten sam panel `cpr` z wyraźnym oznaczeniem „TRENING”, uruchamiany wiadomością „trening RKO”.
- Ćwiczenie tempa w rytm metronomu.
- Krótki quiz po treningu: wariant dla niemowlęcia, kiedy zadzwonić pod 112, gdzie szukać AED. Pytania i odpowiedzi ze źródeł, przygotowuje człowiek.
- Wynik zostaje na telefonie.
- Przypomnienie co kilka miesięcy: opcjonalne, lokalne powiadomienie.
- Nie robimy: uruchamiania treningu z przycisku „Ktoś nie oddycha” (zasada specyfikacji).

## Dane i zależności

Silnik `cpr` z instruktora RKO. Pytania quizu z wytycznych PRC/ERC 2025. Przypomnienia wymagają wtyczki lokalnych powiadomień (nie ma jej w `pubspec.yaml`, nie sprawdzono wyboru).

## Ryzyka i otwarte pytania

- Pomylenie treningu z prawdziwym zdarzeniem. Rekomendacja: stałe oznaczenie „TRENING” i inny kolor akcentu, brak przycisku 112 jako głównego.
- Wykrywanie frazy „trening RKO” nie może kolidować z frazami karty RKO („nie oddycha”). Rekomendacja: testy kolizji w detekcji.
- Przypomnienia i prywatność: wynik tylko lokalnie, bez wysyłania.

## Gotowe, gdy

- Test jednostkowy: sesja treningowa nie uruchamia się z przycisku „Ktoś nie oddycha”, a fraza „nie oddycha” nie wywołuje treningu.
- Test widgetu: panel pokazuje „TRENING”, po zakończeniu quiz, wynik zapisany lokalnie.
- Test na Mi 9T Pro: metronom i quiz działają w trybie samolotowym.
