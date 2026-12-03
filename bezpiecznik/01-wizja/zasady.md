# Zasady

## Cele

- Działa w pełni w trybie samolotowym: czat, mapa, trasy, kompas, pierwsza pomoc, plan 72 h.
- Każda instrukcja ma źródło (dokument i stronę), które można otworzyć jednym dotknięciem.
- Gdy źródła nie zawierają odpowiedzi, aplikacja nie zgaduje faktów: mówi wprost, że poradniki tego nie opisują, i odpowiada ogólnie, bez liczb, dawek i nazw leków. Zdanie bez źródła jest widocznie oznaczone, nie ukryte ([odpowiedzi ze źródłami](../02-funkcje/01-czat/odpowiedzi-ze-zrodlami.md)). 112 tylko przy możliwym zagrożeniu życia.
- Bezpieczeństwo nie zależy od modelu. Wykrywanie zagrożenia życia i kryzysu, przypięte 112, linia 116 123, karty ratunkowe i stały tekst „zadzwoń pod 112” przy ryzyku bez źródła działają w kodzie, zanim i niezależnie od tego, co napisze model ([reguły bezpieczeństwa](../02-funkcje/01-czat/odpowiedzi-ze-zrodlami.md#reguły-bezpieczeństwa-w-kodzie)). Ta warstwa nigdy nie blokuje odpowiedzi, tylko ją uzupełnia.
- Połączenie i SMS wykonuje tylko dotknięcie użytkownika. Aplikacja może je zaproponować, nigdy wykonać sama.
- Z każdego ekranu jedno dotknięcie SOS otwiera panel, w którym 112 to pierwszy i największy przycisk. Połączenie potwierdza systemowe okno telefonu. Przytrzymanie SOS od razu otwiera wybieranie 112.
- Nic nie opuszcza telefonu bez twojej wyraźnej akcji (wysłanie SMS-a, eksport profilu).
- Instrukcje ratujące życie działają nawet wtedy, gdy lokalne AI nie działa.

## Nie-cele

- Nie diagnozujemy chorób i nie dobieramy dawek leków.
- Nie budujemy własnego systemu ostrzegania (to robi Alert RCB).
- Nie zastępujemy mapy PSP „Gdzie się ukryć” ani numeru 112.
- Nie tworzymy kont użytkowników ani usług w chmurze.

## Anty-cele (porażka, nawet jeśli technicznie działa)

- AI podaje instrukcję medyczną, której nie ma w źródłach.
- Osoba w kryzysie (myśli samobójcze, samookaleczenie) dostaje instrukcję pierwszej pomocy zamiast troski, 116 123 i 112.
- W zagrożeniu życia użytkownik czeka na odpowiedź modelu zamiast od razu dostać kartę ratunkową.
- Aplikacja rozładowuje telefon w czasie blackoutu.
- Aplikacja prowadzi do punktu, który nie istnieje, i pokazuje go jako pewny.
- Lokalizacja lub dane o domownikach opuszczają telefon bez wyraźnej akcji użytkownika.

## Projektowanie pod stres

- Jedna decyzja na ekran, krótkie zdania, czasowniki w trybie rozkazującym.
- Odpowiedź od razu do rzeczy: bez wstępów, 1–3 zdania albo do 6 punktów, więcej na prośbę.
- Polski neutralny płciowo, chyba że profil podaje formę zwracania się.
- Duże cele dotyku, obsługa jedną ręką.
- Ważne akcje zawsze w tym samym miejscu (przycisk SOS w prawym górnym rogu każdego ekranu).
- Ciemny motyw w MVP. Tryb kryzysowy (czarne tło, wysoki kontrast, bez animacji) po MVP.
- Stan GPS i baterii widoczny tam, gdzie ma znaczenie (mapa, karta mapy, panel SOS).
- Uczciwość: każdy punkt na mapie i każde źródło ma datę i pochodzenie. Dane niepotwierdzone są wyraźnie oznaczone.
- Na zewnątrz nie używamy określeń typu „AI ratownik”. Bezpiecznik to asystent, który cytuje oficjalne źródła.
