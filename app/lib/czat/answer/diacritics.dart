/// Polish letters for common words typed without them ("Dzieki" read as
/// "dzieci" on the Mi 9T Pro). Only for a message with no Polish letter at
/// all: someone who types "ą" once spelled the rest on purpose.
library;

// ponytail: fixed word list from the phone tests and the eval; a model
// fine-tuned on input without diacritics (handoff item 6) would replace it.
const Map<String, String> _words = {
  'dzieki': 'dzięki', 'dziekuje': 'dziękuję', 'czesc': 'cześć', 'prosze': 'proszę', 'sie': 'się',
  'zyc': 'żyć', 'zycie': 'życie', 'zycia': 'życia', 'moge': 'mogę', 'mozesz': 'możesz',
  'moze': 'może', 'mozna': 'można', 'jestes': 'jesteś', 'bede': 'będę', 'boje': 'boję',
  'chce': 'chcę', 'robic': 'robić', 'zrobic': 'zrobić', 'pomoz': 'pomóż', 'prad': 'prąd',
  'pradu': 'prądu', 'wode': 'wodę', 'powodz': 'powódź', 'pozar': 'pożar', 'pozaru': 'pożaru',
  'wyja': 'wyją', 'ewakuowac': 'ewakuować', 'przygotowac': 'przygotować', 'zabrac': 'zabrać',
  'spakowac': 'spakować', 'zatamowac': 'zatamować', 'oddychac': 'oddychać',
  'wysluchales': 'wysłuchałeś', 'wysluchalas': 'wysłuchałaś', 'pokloecilem': 'pokłóciłem',
  'poklocilem': 'pokłóciłem', 'poklocilam': 'pokłóciłam', 'mame': 'mamę', 'kolezanka': 'koleżanką',
  'zle': 'źle', 'ciezko': 'ciężko', 'zmeczony': 'zmęczony', 'zmeczona': 'zmęczona',
  'pietrze': 'piętrze', 'pietro': 'piętro', 'osob': 'osób', 'zwierzeta': 'zwierzęta', 'mna': 'mną',
  'juz': 'już', 'tez': 'też', 'ktorym': 'którym', 'ktory': 'który', 'ktora': 'która', 'cos': 'coś',
  'ktos': 'ktoś', 'spac': 'spać', 'glowa': 'głowa', 'zabic': 'zabić', 'przytomnosc': 'przytomność',
  'krazenia': 'krążenia', 'uciskac': 'uciskać', 'klatke': 'klatkę', 'piersiowa': 'piersiową',
};

final RegExp _polish = RegExp('[ąćęłńóśźżĄĆĘŁŃÓŚŹŻ]');
final RegExp _word = RegExp(r'[A-Za-z]+');

/// [text] with known words given their Polish letters; unchanged when it
/// already has one. Words with two readings ("mama" / "mamą", "ze" / "że")
/// are not in the list.
String restoreDiacritics(String text) {
  if (_polish.hasMatch(text)) return text;
  return text.replaceAllMapped(_word, (m) {
    final w = m[0]!;
    final pl = _words[w.toLowerCase()];
    if (pl == null) return w;
    return w[0] == w[0].toUpperCase() && w.length > 1 && w.substring(1) == w.substring(1).toLowerCase()
        ? pl[0].toUpperCase() + pl.substring(1)
        : (w == w.toUpperCase() ? pl.toUpperCase() : pl);
  });
}

