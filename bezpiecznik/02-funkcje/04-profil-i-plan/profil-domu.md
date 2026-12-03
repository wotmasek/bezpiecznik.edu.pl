# Profil domu

**Priorytet:** P0 · **Gdzie:** Ekran 0 (pierwsze uruchomienie), edycja: Ustawienia → Profil ([ekran 4](../../03-ekrany/ekran-4-profil.md)) · **Offline:** tak

## Co robi

Zbiera zawczasu informacje o domownikach i mieszkaniu. Profil jest tylko lokalny (bez kont). Służy jako kontekst dla AI: na jego podstawie powstaje [plan 72 h](plan-72h.md), a odpowiedzi w [czacie](../01-czat/czat.md) dotyczą twojej rodziny. Kontakty ICE służą do SMS-ów z [panelu alarmowego](../05-alarm/panel-alarmowy.md).

## Pola profilu

| Grupa | Pola |
|---|---|
| Domownicy | Wiek lub grupa wiekowa, niemowlę, senior, ciąża, niepełnosprawność, ograniczona mobilność |
| Leki | Nazwa, czy wymaga lodówki (np. insulina), zapas w dniach |
| Urządzenia zależne od prądu | Koncentrator tlenu, ssak, wózek elektryczny, pompa |
| Zwierzęta | Gatunek, liczba, transporter |
| Mieszkanie | Piętro, winda, rodzaj ogrzewania, kuchenka (gaz/prąd), piwnica |
| Transport | Samochód, rower, brak |
| Zapasy | Woda, żywność, latarka, radio, powerbank (z datą sprawdzenia) |
| Kontakty alarmowe | Imię i numer bliskich (ICE) |
| Dom na mapie | Pozycja domu: przytrzymanie palca na mapie albo „Jestem w domu: zapisz tę pozycję” w profilu (przytrzymania na mapie nie sprawdzono na telefonie: `adb` nie wstrzykuje gestów w natywny widok mapy). Służy do „zaprowadź mnie do domu” ([mapa w czacie](../03-mapa/mapa.md#w-czacie)) |
| Forma zwracania się | „Pani”, „Pan” albo „Neutralnie” (domyślnie); neutralnie = polski neutralny płciowo |

## Wypełnianie

- Kilka krótkich ekranów, łącznie około 2 minut.
- Każde pole można pominąć.
- Profil można zmienić w każdej chwili. Zmiana działa od następnego czatu (bieżący czat trzyma prompt z początku rozmowy, [lokalne AI](../../05-technologia/lokalne-ai.md#żywa-rozmowa)).

## W czacie

- Profil trafia do promptu modelu jako lista faktów: forma zwracania się, domownicy, leki (z lodówką), zwierzęta, piętro, winda, notatki (`toPromptContext`).
- Pytania o własny dom („ile osób ze mną mieszka?”, „czy mam psa?”, „na którym piętrze mieszkam?”, „co o mnie wiesz?”) model odpowiada z profilu, bez wyszukiwania w poradnikach (`isProfileQuestion`). Czego nie ma w profilu, tego nie wie. Pusty profil: proponuje uzupełnienie.
- Fakt z profilu ważny dla pytania (leki w lodówce przy braku prądu, winda, dziecko, senior, zwierzę) model dodaje jednym zdaniem.

## Prywatność

Profil zostaje w telefonie (szyfrowanie bazy: po MVP). Opuszcza go tylko wtedy, gdy sam go wyeksportujesz albo wyślesz SMS do bliskich z dołączonymi danymi z profilu (można to wyłączyć). Można go wyeksportować lub usunąć w [ustawieniach](../../03-ekrany/ekran-3-ustawienia.md).
