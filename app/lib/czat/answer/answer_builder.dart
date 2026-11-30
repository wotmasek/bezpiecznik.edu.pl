/// Builds [AssistantAnswer]s (panels + source records) for the pipeline.
library;

import '../../ratunek/detect/normalize.dart';
import 'answer_prompt.dart' show kAnswerMaxTokens;
import 'conversation.dart';
import '../retrieval/retriever.dart';
import '../templates/md_text.dart' show MdKind, parseMd;
import '../templates/panel_model.dart';

/// How many chunks the quote fallback shows.
const int kFallbackQuotes = 3;

/// Note under a quote fallback after the model timed out (ekran-1-czat.md).
const String kLlmTimeoutNote = 'Model nie odpowiedział na czas. Pokazuję fragmenty źródeł.';

Map<String, Object?> _sourceJson(KbChunk c) => {
  'source_id': c.id,
  'doc_id': c.docId,
  'doc_title': c.title,
  'doc_short': c.docShort,
  'publisher': c.publisher,
  'page_label': c.pageLabel,
  'pdf_page': c.pdfPage,
  'text': c.text,
};

const Map<String, Object?> _callPanel = {'type': 'call'};

List<Map<String, Object?>> _withCall(
  List<Map<String, Object?>> panels,
  bool risk,
) => [if (risk) _callPanel, ...panels];

/// `[1]`, `[1, 2]`, `[1][2]` with the punctuation right after it.
final _cite = RegExp(r'\s*((?:\[\s*\d+(?:\s*,\s*\d+)*\s*\]\s*)+)([.,;:!?]*)');

/// Sentences of [text] split at its citations: each segment ends where a
/// citation stood (marker removed, punctuation kept) and carries the chunk
/// id of the first valid snippet number; unknown numbers are dropped.
List<({String text, String? id})> citedSegments(String text, List<KbChunk> chunks) {
  String? idOf(String marks) {
    for (final m in RegExp(r'\d+').allMatches(marks)) {
      final n = int.parse(m[0]!);
      if (n >= 1 && n <= chunks.length) return chunks[n - 1].id;
    }
    return null;
  }

  final out = <({String text, String? id})>[];
  var last = 0;
  for (final m in _cite.allMatches(text)) {
    final seg = text.substring(last, m.start) + m[2]!;
    final id = idOf(m[1]!);
    last = m.end;
    if (seg.trim().isEmpty) continue;
    out.add((text: seg, id: id));
  }
  if (last < text.length && text.substring(last).trim().isNotEmpty) {
    out.add((text: text.substring(last), id: null));
  }
  return out;
}

/// Numbers of [text] (digits, `1,5` == `1.5`) missing from the cited chunk.
bool numberNotInSource(String text, KbChunk? c) {
  if (c == null) return false;
  String norm(String s) => s.replaceAll(',', '.');
  final src = norm(c.original ?? c.text) + norm(c.text);
  // Emergency and help-line numbers are not facts from a page (phone test:
  // "Zadzwoń pod 112" got "sprawdź w źródle").
  final t = text.replaceAll(RegExp(r'\b(?:112|116\s?123|116\s?111|997|998|999)\b'), '');
  return RegExp(r'\d+(?:[.,]\d+)?').allMatches(t).any((m) => !src.contains(norm(m[0]!)));
}

/// The answer from the model's free markdown (citations.md): a numbered list
/// is a `steps` panel, a `- ` list a `bullets` panel, a paragraph chat text;
/// `[n]` becomes the source of snippet n. `call` goes first on [risk]; a
/// [crisis] reply always carries the 116 123 / 112 line. Never a form/todo.
/// The chunk an uncited sentence was written from, or null: at least 60%
/// (and 3) of its content words, compared by a 5-letter stem, occur in one
/// chunk. The 2B model often copies a guide without "[n]" (gate m01, m09,
/// u07), which showed correct steps as "bez źródła" and dropped the sources.
String? recoverCitation(String text, List<KbChunk> chunks) {
  List<String> stems(String t) => [
    for (final w in normalizePl(t).split(' '))
      if (w.length >= 4 && !_glue.contains(w)) w.length > 5 ? w.substring(0, 5) : w,
  ];
  final words = stems(text);
  if (words.length < 3) return null;
  String? best;
  var bestHits = 0;
  for (final c in chunks) {
    final have = stems(c.text).toSet();
    final hits = words.where(have.contains).length;
    if (hits > bestHits) {
      bestHits = hits;
      best = c.id;
    }
  }
  return bestHits >= 3 && bestHits >= 0.6 * words.length ? best : null;
}

const _glue = {
  'jest', 'oraz', 'przez', 'ktore', 'ktory', 'ktora', 'jesli', 'tego', 'takze', 'sobie', 'bardzo',
  'mozesz', 'jako', 'tylko', 'moze', 'przy', 'kiedy', 'zawsze', 'wiec', 'aby', 'albo', 'lub', 'nich', 'jego',
};

AssistantAnswer buildMarkdownAnswer(
  String text,
  List<KbChunk> chunks, {
  required bool risk,
  bool crisis = false,
}) {
  final panels = <Map<String, Object?>>[];
  final used = <String>{};
  String? title;
  final plain = <String>[];
  void flushPlain() {
    if (plain.isEmpty) return;
    panels.add({'type': 'chat_text', 'text': plain.join('\n\n')});
    plain.clear();
  }

  final byId = {for (final c in chunks) c.id: c};
  // Stretch of citations.md: a number not in the cited chunk is marked, not deleted.
  bool check(String t, String? id) => id != null && numberNotInSource(t, byId[id]);

  Map<String, Object?> item(String t) {
    final segs = citedSegments(t, chunks);
    final text = segs.map((s) => s.text).join().trim();
    final id = segs.map((s) => s.id).whereType<String>().firstOrNull ?? recoverCitation(text, chunks);
    if (id != null) used.add(id);
    // D2: an uncited list item is shown with "bez źródła", not deleted.
    return {'text': text, 'source_id': ?id, if (check(text, id)) 'check': true, if (id == null) 'unsourced': true};
  }

  text = cleanAnswerText(text);
  for (final b in parseMd(text)) {
    switch (b.kind) {
      case MdKind.heading:
        flushPlain();
        title = b.text.replaceAll('**', '');
      case MdKind.numbered || MdKind.bullet:
        flushPlain();
        final type = b.kind == MdKind.numbered ? 'steps' : 'bullets';
        final last = panels.isEmpty ? null : panels.last;
        final it = item(b.text);
        if ((it['text'] as String).isEmpty) continue;
        if (last != null && last['type'] == type && title == null) {
          (last['items']! as List).add(it);
        } else {
          panels.add({'type': type, 'title': title ?? '', 'items': [it]});
          title = null;
        }
      case MdKind.paragraph:
        if (title != null) {
          plain.add('**$title**');
          title = null;
        }
        var segs = citedSegments(b.text, chunks);
        if (segs.every((s) => s.id == null)) {
          final clean = segs.map((s) => s.text).join().trim();
          final recovered = recoverCitation(clean, chunks);
          if (recovered == null) {
            if (clean.isNotEmpty) plain.add(clean);
            continue;
          }
          segs = [(text: clean, id: recovered)];
        }
        flushPlain();
        used.addAll(segs.map((s) => s.id).whereType<String>());
        panels.add({
          'type': 'chat_text',
          'text': segs.map((s) => s.text).join().trim(),
          'items': [
            for (final (i, s) in segs.indexed)
              {
                'text': i == 0 ? s.text.trimLeft() : s.text,
                'source_id': ?s.id,
                if (check(s.text, s.id)) 'check': true,
              },
          ],
        });
    }
  }
  if (title != null) plain.add('**$title**');
  if (crisis && !text.contains('116 123')) plain.add(kCrisisHelpLine);
  flushPlain();
  return AssistantAnswer.fromJson({
    'origin': 'ai',
    'panels': _withCall(panels, risk || crisis),
    'sources': {
      for (final c in chunks)
        if (used.contains(c.id)) c.id: _sourceJson(c),
    },
  });
}

/// Quote panels of the best chunks (sourced, no model text). [modelOff] marks
/// the "no AI" origin (engine unavailable); validation failures stay `ai`.
AssistantAnswer buildQuoteFallback(
  List<KbChunk> chunks, {
  required bool risk,
  required bool modelOff,
  String? note,
}) {
  final top = chunks.take(kFallbackQuotes).toList();
  return AssistantAnswer.fromJson({
    'origin': modelOff ? 'no_ai' : 'ai',
    'note': ?note,
    'panels': _withCall([
      for (final c in top) {'type': 'quote', 'source_id': c.id},
    ], risk),
    'sources': {for (final c in top) c.id: _sourceJson(c)},
  });
}

/// The two calm refusals. Never carries a `call` panel except for a risk
/// phrase in a `noSource` case (spec: "Gdy wiadomość zawiera frazę ryzyka,
/// aplikacja dodaje szablon call"). Off-topic never gets 112.
/// A conversational reply. A crisis reply starts with the call panel (pinned
/// 112) and always ends with the 116 123 / 112 line.
AssistantAnswer buildChatReply(String text, {bool crisis = false}) {
  final t = crisis && !text.contains('116 123') ? '$text\n\n$kCrisisHelpLine' : text;
  return AssistantAnswer.fromJson({
    'origin': 'ai',
    'panels': _withCall([
      {'type': 'chat_text', 'text': t},
    ], crisis),
  });
}

/// A risk sentence with no rescue card and no matching guide fragment (gate
/// m07, t05: the model improvised fire steps for drowning). No model steps:
/// 112 first and one fixed line.
const String kRiskNoSourceText =
    'Moje poradniki nie opisują tej sytuacji, więc nie podam kroków. '
    'Zadzwoń pod 112 i postępuj według poleceń dyspozytora.';

AssistantAnswer buildRiskNoSource() => AssistantAnswer.fromJson({
  'origin': 'rules',
  'panels': _withCall([
    {'type': 'chat_text', 'text': kRiskNoSourceText},
  ], true),
});

/// "Tak" after a question about urgent help ([confirmsEmergency]).
const String kConfirmedEmergencyText = 'Zadzwoń teraz pod 112 i opisz dyspozytorowi objawy.';

AssistantAnswer buildConfirmedEmergency() => AssistantAnswer.fromJson({
  'origin': 'rules',
  'panels': _withCall([
    {'type': 'chat_text', 'text': kConfirmedEmergencyText},
  ], true),
});

AssistantAnswer buildRefusal(NoSourceKind kind, {bool risk = false}) {
  final callAllowed = risk && kind == NoSourceKind.noSource;
  return AssistantAnswer.fromJson({
    'origin': 'refusal',
    'panels': _withCall([
      {'type': 'no_source', 'kind': kind.jsonValue},
    ], callAllowed),
  });
}

/// Model text before parsing (docs/06-answers/style.md):
/// - placeholders and word "citations" the model invents ("[n]", "[Profil
///   domu]", "[Poradnik]") are removed; numeric [n] stay for the sources;
/// - a garbled help line ("116 lub 123", "116-123") becomes "116 123";
/// - a leading "Rozumiem, że …" / "Oczywiście, …" opener is dropped and the
///   rest of the sentence kept ("Rozumiem, że czujesz lęk" -> "Czujesz lęk").
String cleanAnswerText(String text) {
  // "[Poradnik 1]", "[Źródło 2]" -> "[1]", "[2]".
  var t = text.replaceAllMapped(RegExp(r'\[[^\]\d]{2,30}?\s*(\d+)\]'), (m) => '[${m[1]}]');
  t = t.replaceAll(RegExp(r'\s*\[(?:n|[^\]\d]{2,40})\]'), '');
  // Mi 9T Pro: the help line came out as "116 lub 123". 116 111 is another line.
  t = t.replaceAll(RegExp(r'\b116(?:[\s\-–/,.]*(?:lub|i|albo|oraz)?[\s\-–/,.]*)123\b'), '116 123');
  final opener = RegExp(r'^\s*(?:Rozumiem|Oczywiście|Jasne|Świetne pytanie|Dobre pytanie)[,!.]?\s*(?:że\s+)?', caseSensitive: false);
  final m = opener.firstMatch(t);
  if (m != null && m.end < t.length) {
    final rest = t.substring(m.end);
    t = rest[0].toUpperCase() + rest.substring(1);
  }
  return t;
}

/// Whether the model most likely stopped at the token limit (estimate: ~0.31
/// tokens per char). Near the limit, text without a final punctuation mark
/// counts as cut mid-sentence. Drives the "Pokaż więcej" button.
bool looksTruncated(String text) {
  final t = text.trim();
  final tokens = t.length * 0.31;
  if (tokens >= kAnswerMaxTokens - 15) return true;
  return tokens >= kAnswerMaxTokens * 0.8 && !RegExp(r'[.!?:;)"”»*]$').hasMatch(t);
}
