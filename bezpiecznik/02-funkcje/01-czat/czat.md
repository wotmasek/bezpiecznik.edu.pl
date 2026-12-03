# Czat z Bezpiecznikiem

**Priorytet:** P0 · **Gdzie:** Ekran 1 Czat (ekran główny, [opis ekranu](../../03-ekrany/ekran-1-czat.md)) · **Offline:** tak

## Co robi

Użytkownik opisuje sytuację własnymi słowami. Bezpiecznik odpowiada krótko, jak w rozmowie: kroki, lista albo kilka zdań, ułożone w [panele](panele.md). Fakty z poradników mają przypis `[n]` ze źródłem i stroną. Odpowiedź uwzględnia [profil domu](../04-profil-i-plan/profil-domu.md) i poprzednie wiadomości w tym czacie.

## Ekran startowy

- Pole wiadomości na dole ekranu.
- Wiele czatów: lista w panelu bocznym, nowy czat otwiera się pusty.
- Szybkie przyciski na pustym nowym czacie, dla osób, które w stresie nie napiszą zdania: **Ktoś nie oddycha**, **Brak prądu**, **Alarm / schron**, **Ewakuacja**.
- Historia rozmowy zapisana tylko na telefonie.

## Przepływ odpowiedzi

Szczegóły techniczne: [agent i moduły](../../05-technologia/agent-i-moduly.md).

1. **Zagrożenie życia.** Lista fraz z dopasowaniem przybliżonym (łapie literówki, np. „nie oddyhca”) od razu wstawia do czatu [kartę ratunkową](../02-pierwsza-pomoc/karty-ratunkowe.md) z przyciskiem 112. Model AI nie bierze w tym udziału.
2. **Mapa i plecak.** „Gdzie jest schron”, „najbliższy szpital”, „zaprowadź mnie do domu” → karta mapy ([mapa w czacie](../03-mapa/mapa.md#w-czacie)). „Co spakować do plecaka” → lista PSP do odhaczania ([plecak](../04-profil-i-plan/plecak-ewakuacyjny.md)). Bez modelu.
3. **Wyszukiwanie** w bazie wiedzy: hybrydowe (słowa i wektory), przy każdym innym pytaniu. Nigdy nie zatrzymuje pytania.
4. **Odpowiedź modelu.** Lokalny model dostaje do 3 fragmentów, profil i rozmowę. Zawsze odpowiada. Fakty z fragmentów oznacza `[n]`. Gdy fragmenty nie pasują, mówi, że poradniki tego nie opisują, i odpowiada ogólnie, bez liczb i dawek. Zasady: [odpowiedzi ze źródłami](odpowiedzi-ze-zrodlami.md).
5. **Bezpieczeństwo.** Fraza ryzyka (pożar, gaz, wypadek…) przypina „Zadzwoń 112” od razu, zanim model skończy. Kryzys (myśli samobójcze, samookaleczenie, panika) dostaje troskę, 116 123 i 112. Ryzyko bez karty i bez źródła dostaje stały tekst z 112 zamiast kroków modelu.
6. **Wyświetlenie.** Tekst modelu staje się szablonami: lista numerowana → kroki, punkty → lista, akapit → tekst. Przypisy prowadzą do listy „Źródła · n”, a wiersz listy otwiera podgląd PDF na tej stronie (szablon `quote`, [szablony czatu](../../03-ekrany/szablony-czatu.md)). Punkt bez źródła ma dopisek „bez źródła”, liczba spoza źródła „sprawdź w źródle”.

## Kontekst przekazywany asystentowi

| Dane | Skąd | Do czego |
|---|---|---|
| Forma zwracania się, domownicy, leki, zwierzęta, piętro, winda | Profil domu (`toPromptContext`), w prompcie systemowym | Dopasowanie odpowiedzi; odpowiedzi o własnym domu |
| Poprzednie pytanie i odpowiedzi | Historia czatu (żywa rozmowa w silniku) | Dopytania („a ile wody?”) |
| Fragmenty poradników | Wyszukiwanie | Fakty z przypisem `[n]` |
| Pozycja, dom na mapie | GPS, profil | Tylko karta mapy (bez modelu) |

Bateria nie trafia do modelu. Przy niskiej baterii aplikacja może przejść w tryb bez AI ([ustawienia](../../03-ekrany/ekran-3-ustawienia.md)).

## Tryb bez AI

Gdy model jest wyłączony, niepobrany albo nie odpowiada, czat działa jako wyszukiwarka: pokazuje do 3 pasujących fragmentów źródeł (`quote`), a bez fragmentów spokojną [odmowę](odpowiedzi-ze-zrodlami.md#odmowa). Karty ratunkowe, mapa, plecak i SOS działają bez zmian.
