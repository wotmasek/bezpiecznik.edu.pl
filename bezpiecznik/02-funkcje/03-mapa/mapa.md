# Mapa offline

**Priorytet:** P0 · **Gdzie:** Ekran 2 Mapa · **Offline:** tak

## Co robi

Pokazuje mapę z ulicami, punktami schronienia i pomocy oraz trasę do celu, bez internetu.

## Dwa poziomy mapy

| Poziom | Zasięg | Zawartość | Kiedy jest w telefonie |
|---|---|---|---|
| Uproszczona | Cała Polska | Główne drogi i ulice, miejscowości, rzeki | Zawsze, pobierana przy instalacji |
| Szczegółowa | Jedno województwo | Wszystkie ulice, adresy, budynki | Województwo użytkownika, pobierane po pierwszym uruchomieniu; kolejne przez [paczki regionów](paczki-regionow.md) |

## Elementy ekranu

- Pozycja użytkownika i kierunek patrzenia.
- [Punkty schronienia i pomocy](punkty-schronienia.md) z filtrami.
- Przycisk **Najbliższy schron**: jedna lista trzech najbliższych punktów z odległością i kierunkiem.
- Przycisk **Prowadź**: [trasa](trasy.md) do wybranego punktu.
- Przełącznik na [kompas](kompas.md).
- Wskaźnik, czy jesteś na obszarze mapy szczegółowej.

## Zasady

- Punkty potwierdzone i niepotwierdzone mają różne symbole.
- Każdy punkt pokazuje źródło i datę.
- W MVP mapa ma jeden styl ciemny. Przy niskiej baterii ma ograniczone odświeżanie. Styl jasny i ciemny tryb kryzysowy: po MVP.

## W czacie

Moduł mapy (`map`, [agent i moduły](../../05-technologia/agent-i-moduly.md#rejestr)) odpowiada bez modelu, w mniej niż sekundę, kartą `map` ([szablon](../../03-ekrany/szablony-czatu.md#map)). Rozpoznaje frazy w kodzie (`app/lib/czat/intent/shelter_intent.dart`):

| Pytanie | Cel karty |
|---|---|
| „schron”, „najbliższy schron”, „gdzie iść”, „gdzie się ukryć” | `nearest_shelter` |
| „gdzie jest szpital”, „najbliższy SOR” (sama wzmianka o szpitalu bez prośby o miejsce nie wystarcza) | `nearest_hospital` |
| „zaprowadź mnie do domu”, „jak wrócić do domu” | `home` |

- Pytanie informacyjne („co to jest schron?”, „jak zabezpieczyć dom?”) nie otwiera mapy: idzie do [odpowiedzi ze źródłami](../01-czat/odpowiedzi-ze-zrodlami.md).
- Karta `home` („Droga do domu”) pokazuje odległość i „Prowadź do domu” (mapa z linią do domu i kompasem). Bez domu w profilu: „Nie znam Twojego domu.” i przycisk „Ustaw dom na mapie”.
- Fraza ryzyka w tym samym pytaniu („pożar, gdzie uciekać”) dodaje `call` przed kartą.
- Szybki przycisk „Alarm / schron” daje odpowiedź o sygnałach alarmowych z kartą najbliższego schronu, „Ewakuacja” listę do plecaka z kartą schronu.

Trasa po drogach i wyszukiwanie adresów offline jeszcze nie działają: dziś prowadzenie jest w linii prostej z kompasem ([trasa piesza](../../10-do-zrobienia/trasy-piesze.md), [trasa samochodowa](../../10-do-zrobienia/trasa-samochodowa.md)).
