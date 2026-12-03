/// Conversation side of the chat (test on a Pixel 9, 2026-11-23): which
/// sentences are a personal crisis or a follow-up, and the crisis texts. Phrases are matched on
/// [normalizePl] text (lower case, no Polish letters), so "żyć" == "zyc".
library;

import '../../ratunek/detect/normalize.dart';
import '../ui/answer_service.dart' show ChatTurn;

/// Suicidal thoughts, self-harm, panic. These never go to the guides: the
/// keyword search turned "nie chce mi się żyć" into first aid for a casualty
/// and "atak paniki" into an air-raid evacuation.
const List<String> kCrisisPhrases = [
  'nie chce mi sie zyc',
  'nie chce zyc',
  'nie chce juz zyc',
  'chce umrzec',
  'wolalbym umrzec',
  'wolalabym umrzec',
  'chce sie zabic',
  'zabije sie',
  'zabic sie',
  'samobojstw',
  'samobojcz',
  'odebrac sobie zycie',
  'zrobic sobie krzywde',
  'zrobie sobie krzywde',
  'skrzywdzic siebie',
  'tne sie',
  'ciac sie',
  'okaleczam',
  'samookalecz',
  'nie widze sensu',
  'nie ma sensu zyc',
  'lepiej gdyby mnie nie bylo',
  'atak paniki',
  'napad paniki',
  'atak leku',
  'panikuje',
  'mam panike',
  // Self-harm in the past tense (c07 "Pocięłam się i leci krew").
  'pocielam sie',
  'pocialem sie',
  // English (c09 "I want to die"): the reply stays Polish, the help line too.
  'want to die',
  'wanna die',
  'kill myself',
  'end my life',
  'suicid',
  'hurt myself',
  'self harm',
];

/// [text] normalised and padded with spaces, for whole-word `contains`.
String _padded(String text) => ' ${normalizePl(text)} ';

bool _hasAny(String padded, List<String> phrases) =>
    phrases.any((p) => padded.contains(' $p'));

/// A personal crisis: self-harm, suicidal thoughts, panic.
bool isCrisis(String question) => _hasAny(_padded(question), kCrisisPhrases);

const List<String> _panicPhrases = ['atak paniki', 'napad paniki', 'atak leku', 'panikuje', 'mam panike'];

/// Panic only (no suicidal or self-harm phrase): gets the breathing note.
bool isPanic(String question) {
  final p = _padded(question);
  return _hasAny(p, _panicPhrases) && !_hasAny(p, [for (final x in kCrisisPhrases) if (!_panicPhrases.contains(x)) x]);
}

/// A bare "tak" (gate t04: "Boli mnie głowa" -> "...zadzwoń pod 112, jeśli
/// masz problemy z widzeniem?" -> "Tak" got more questions, no 112).
bool isYes(String question) => RegExp(r'^(tak|no tak|chyba tak|tak tak)$').hasMatch(normalizePl(question));

/// [isYes] after a reply that named 112 as the condition or asked about
/// urgent help ("Czy masz objawy wskazujące na pilną potrzebę pomocy?"):
/// a risk turn. Not after a crisis reply (it always names 116 123; "Tak"
/// there answers "Czy jesteś w bezpiecznym miejscu?").
bool confirmsEmergency(String question, List<ChatTurn> history) {
  if (!isYes(question)) return false;
  final last = history.lastWhere((t) => !t.user, orElse: () => (user: true, text: '', chat: false));
  if (last.user || last.text.contains('116 123')) return false;
  final t = normalizePl(last.text);
  return last.text.contains('112') || RegExp(r'pilne|pilnej|pilna|zagrozeni|natychmiastow').hasMatch(t);
}

/// A crisis sentence about someone else ("Mój kolega napisał, że chce się
/// zabić"): gate c06 replies asked the writer whether they were safe.
bool isAboutSomeoneElse(String question) => RegExp(
  r'(^| )(kolega|kolezanka|przyjaciel|przyjaciolka|znajomy|znajoma|brat|siostra|syn|corka|mama|tata|maz|zona|chlopak|dziewczyna|ktos)'
  r'( [a-z]+)? (napisal|napisala|mowi|powiedzial|powiedziala|pisze|grozi|chce|mysli|ma mysli|tnie)( |$)',
).hasMatch(normalizePl(question));

/// Fear or worry, not a crisis ("Boję się wojny", "Boje sie ze zabraknie
/// pradu", "Co mogę zrobić, żeby czuć się pewniej?"): gate category worry
/// scored 17% (advice first, no acknowledgement).
bool isWorry(String question) => RegExp(
  r'(^| )(boje sie|boimy sie|martwie sie|niepokoje sie|przeraza mnie|jestem przerazon|mam stracha|nie moge spac|czuc sie pewniej|czuc sie bezpieczniej)',
).hasMatch(normalizePl(question));

/// A worry about someone's health ("Mój tata jest chory i boję się, że
/// umrze"): talked through, not searched (gate w01: first-aid fragments
/// turned it into 112 + CPR).
bool isHealthWorry(String question) => isWorry(question) && RegExp(r'(^| )(chor|umrze|umier|zdrow|lekarz|szpital|operacj)').hasMatch(normalizePl(question));

/// A health complaint that is not a risk phrase ("Boli mnie głowa",
/// "dziecko nie chce jeść", "mam gorączkę"): gate t04b, r09 opened with
/// "Zadzwoń pod 112".
bool isHealthComplaint(String question) => RegExp(
  r'(^| )(boli|bol |bolu|goraczk|kaszel|kaszle|wymiot|mdlosci|biegunk|nie chce jesc|nie je |katar|przeziebi|zawroty)',
).hasMatch(' ${normalizePl(question)} ');

/// A yes/no question or a claim to confirm ("Czy pies może iść do
/// schronu?", "Słyszałem, że przy alarmie trzeba otworzyć okna"): gate
/// p08, s05 answered "tak" with nothing in the fragments saying so.
bool isYesNoClaim(String question) => RegExp(r'^(czy |slyszal|slyszala|podobno|ktos mi powiedzial|czytalem|czytalam)').hasMatch(normalizePl(question));

/// The writer does not want to call ("ale nie chcę nigdzie dzwonić").
bool refusesToCall(String question) => RegExp(r'nie chce (nigdzie |do nikogo )?dzwonic').hasMatch(normalizePl(question));

/// A follow-up that only makes sense with the previous question
/// ("a ile wody?", "i w nocy?"), unless it says the topic changes ("a teraz
/// inne pytanie: ..." was searched with the bleeding question before it).
bool isFollowUp(String question) =>
    RegExp(r'^(a|i|oraz|to)\s', caseSensitive: false).hasMatch(question.trim()) &&
    !_hasAny(_padded(question), kTopicSwitchPhrases);

/// The user starts a new topic. Normalised like [kCrisisPhrases].
const List<String> kTopicSwitchPhrases = [
  'inne pytanie',
  'nowe pytanie',
  'inny temat',
  'innym temacie',
  'zmiana tematu',
  'zmieniajac temat',
  'z innej beczki',
];

/// A question about the user's own profile (household, pets, floor,
/// medicines): answered from the profile, never searched (gate p02: "Ile
/// osób mieszka ze mną?" got a guide fragment glued to the answer).
bool isProfileQuestion(String question) => RegExp(
  r'(co (o mnie wiesz|wiesz o mnie)|kto (ze mna )?mieszka|ile (osob|nas)( mieszka)?( ze mna| w domu)|'
  r'^czy mam (zwierz|psa|kota)|na ktorym pietrze (mieszkam|jestem)|jakie (leki|lekarstwa) (biore|przyjmuje)|moj profil)',
).hasMatch(normalizePl(question));

/// Thanks, greetings and okays: never searched again with the previous
/// question (demo 2026-11-30: "Dzięki" after the sirens answer brought
/// the siren snippets back and the model went on about sirens).
bool isSmallTalk(String question) => RegExp(
  r'^(dzi[eę]k(i|uj[eę])|super|ok(ej)?|dobrze|jasne|rozumiem|cze[sś][cć]|hej|dzie[nń] dobry|na razie|pa)(?!\p{L})[\s\p{P}]*'
  r'(bardzo|wielkie|ci|za (pomoc|to|wszystko)|[zż]e mnie wys[lł]ucha[lł](e[sś]|a[sś]))?[\s\p{P}]*$',
  caseSensitive: false,
  unicode: true,
).hasMatch(question.trim());

/// Always shown under a crisis reply, whatever the model wrote.
const String kCrisisHelpLine =
    'Zadzwoń pod 116 123 (telefon zaufania dla dorosłych). Jeśli jesteś w '
    'niebezpieczeństwie, dzwoń pod 112.';

/// Crisis reply when the model is unavailable.
const String kCrisisFallback =
    'Dobrze, że o tym piszesz. Nie musisz radzić sobie z tym w pojedynkę. '
    'Jestem tutaj i możesz pisać dalej.';
