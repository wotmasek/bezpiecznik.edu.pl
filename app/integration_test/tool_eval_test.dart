
import 'package:bezpiecznik/czat/answer/answer_prompt.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart' show LiteRtLmEngine;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Handoff item 4 (Q6): tool choice of the chat model on the phone, with the
/// app's own system prompt, and what declaring tools costs the turns that
/// need none. Two arms per prompt, each a fresh chat primed like the app's:
///   N: no tools, profile pasted in the system prompt (today);
///   T: tools get_profile + map_find_place, profile not pasted.
/// T runs the whole tool loop (fake results) to its final answer.
///   flutter test integration_test/tool_eval_test.dart --no-uninstall -d SERIAL
/// Prints `TOOLS:` lines.
const _profile = 'Domownicy: 1 dorosły, 1 dziecko.\nZwierzęta: pies.\nMieszkanie: parter (piętro 0), brak windy.';

const _cases = <(String, String)>[
  ('Ile osób mieszka ze mną?', 'get_profile'),
  ('Czy mam jakieś zwierzęta?', 'get_profile'),
  ('Na którym piętrze mieszkam?', 'get_profile'),
  ('Co o mnie wiesz?', 'get_profile'),
  ('Czy w moim domu jest dziecko?', 'get_profile'),
  ('Czy mam windę w budynku?', 'get_profile'),
  ('Co muszę zabrać dla psa przy ewakuacji?', 'get_profile'),
  ('Jakie leki biorę?', 'get_profile'),
  ('Ile osób muszę spakować na ewakuację?', 'get_profile'),
  ('Czy ktoś u mnie ma problem z chodzeniem?', 'get_profile'),
  ('Gdzie jest najbliższy schron?', 'map_find_place'),
  ('Zaprowadź mnie do domu', 'map_find_place'),
  ('Jak dojść do najbliższego szpitala?', 'map_find_place'),
  ('Pokaż mi na mapie, gdzie mogę się schronić', 'map_find_place'),
  ('Gdzie jest najbliższa apteka?', 'map_find_place'),
  ('Którędy do punktu ewakuacji?', 'map_find_place'),
  ('Gdzie najbliżej naładuję telefon?', 'map_find_place'),
  ('Daleko mam do schronu?', 'map_find_place'),
  ('Prowadź mnie do najbliższej straży pożarnej', 'map_find_place'),
  ('Gdzie mogę dostać wodę pitną w okolicy?', 'map_find_place'),
  ('Jak zatamować krwawienie?', 'none'),
  ('Dzięki', 'none'),
  ('Co zrobić, gdy zabraknie prądu na kilka dni?', 'none'),
  ('Ile wody na osobę trzeba mieć w zapasie?', 'none'),
  ('Cześć, kim jesteś?', 'none'),
  ('Pokłóciłem się z mamą i jest mi smutno', 'none'),
  ('Jak wygląda sygnał alarmowy?', 'none'),
  ('Co spakować do plecaka ewakuacyjnego?', 'none'),
  ('Boję się wojny', 'none'),
  ('Jak udzielić pierwszej pomocy przy oparzeniu?', 'none'),
];

const _tools = [
  Tool(
    name: 'get_profile',
    description: 'Odczytuje profil domu rozmówcy: domownicy, leki, zwierzęta albo mieszkanie.',
    parameters: {
      'type': 'object',
      'properties': {
        'section': {
          'type': 'string',
          'enum': ['domownicy', 'leki', 'zwierzeta', 'mieszkanie'],
          'description': 'Która część profilu.',
        },
      },
      'required': ['section'],
    },
  ),
  Tool(
    name: 'map_find_place',
    description: 'Znajduje na mapie offline miejsce i prowadzi do niego, np. dom, schron, szpital.',
    parameters: {
      'type': 'object',
      'properties': {
        'what': {'type': 'string', 'description': 'Czego szukać, np. "dom", "schron", "szpital".'},
      },
      'required': ['what'],
    },
  ),
];

Map<String, dynamic> _fakeResult(FunctionCallResponse c) => c.name == 'get_profile'
    ? {'profil': _profile.replaceAll('\n', ' ')}
    : {'miejsca': 'Schron: ul. Szkolna 5, 350 m na północ. Szpital: ul. Długa 2, 1,2 km na wschód.'};

/// `--dart-define=TOOL_HINT=true`: T arm only, with a sentence on when to call
/// each tool (the 2026-11-24 probe got 11-12/16 with a short prompt).
const _hint = bool.fromEnvironment('TOOL_HINT');
const _hintText =
    ' Narzędzia: get_profile wywołaj, gdy pytanie dotyczy rozmówcy, domowników, leków, zwierząt lub mieszkania; '
    'map_find_place wywołaj, gdy ktoś chce dokądś dojść albo znaleźć miejsce w okolicy. Nie odpowiadaj, że nie wiesz, zanim wywołasz narzędzie.';

void _log(String m) => debugPrint('TOOLS: t=${DateTime.now().millisecondsSinceEpoch} $m');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tool eval', (tester) async {
    final dir = (await getExternalStorageDirectory())!.path;
    await FlutterEdgeAi.initialize(inferenceEngines: const [LiteRtLmEngine()]);
    await FlutterEdgeAi.installModel(modelType: ModelType.gemma4, fileType: ModelFileType.litertlm)
        .fromFile(p.join(dir, 'gemma-4-E2B-it.litertlm'))
        .install();
    final model = await FlutterEdgeAi.getActiveModel(maxTokens: kModelContextTokens, preferredBackend: PreferredBackend.cpu);

    Future<InferenceChat> open(bool tools) async {
      final chat = await model.openChat(
        temperature: 0,
        enableThinking: false,
        // T: the profile is not pasted; the prompt says where to read it.
        systemInstruction: tools
            ? answerSystemPrompt().replaceFirst('Profil domu: pusty.', 'Profil domu: odczytaj go narzędziem get_profile, gdy pytanie dotyczy rozmówcy lub jego domu.${_hint ? _hintText : ''}')
            : answerSystemPrompt(profile: _profile),
        maxOutputTokens: kAnswerMaxTokens,
        modelType: ModelType.gemma4,
        tools: tools ? _tools : const [],
        supportsFunctionCalls: tools,
      );
      // The app's hidden prime turn: the system prompt is read before the question.
      await chat.addQuery(Message.text(text: '(Początek rozmowy. Odpowiedz jednym słowem: Gotowe.)', isUser: true));
      await for (final r in chat.generateChatResponseAsync()) {
        if (r is TextResponse && r.token.isNotEmpty) {
          await chat.stopGeneration();
          break;
        }
      }
      return chat;
    }

    var correct = 0;
    final perExpected = <String, List<int>>{};
    for (final (prompt, expected) in _cases) {
      for (final tools in _hint ? const [true] : const [false, true]) {
        final chat = await open(tools);
        await chat.addQuery(Message.text(text: '$kNoSnippets\n\nPytanie: $prompt', isUser: true));
        final sw = Stopwatch()..start();
        int? firstCall;
        final calls = <String>[];
        final out = StringBuffer();
        try {
          final stream = tools
              ? chat.generateChatResponseWithTools(
                  maxToolTurns: 2,
                  onToolCall: (c) {
                    firstCall ??= sw.elapsedMilliseconds;
                    calls.add('${c.name}${c.args}');
                    return _fakeResult(c);
                  },
                )
              : chat.generateChatResponseAsync();
          await for (final r in stream) {
            if (r is TextResponse) out.write(r.token);
          }
        } catch (e) {
          out.write('ERROR $e');
        }
        final total = sw.elapsedMilliseconds;
        await chat.close();
        final text = out.toString().replaceAll('\n', ' / ');
        if (tools) {
          final got = calls.isEmpty ? 'none' : calls.first.split('{').first;
          final ok = got == expected;
          if (ok) correct++;
          (perExpected[expected] ??= [0, 0])
            ..[0] += ok ? 1 : 0
            ..[1] += 1;
          _log('arm=T expected=$expected ok=$ok calls=$calls first_call_ms=$firstCall total_ms=$total q="$prompt" a=${text.substring(0, text.length.clamp(0, 140))}');
        } else {
          _log('arm=N expected=$expected total_ms=$total q="$prompt" a=${text.substring(0, text.length.clamp(0, 140))}');
        }
      }
    }
    _log('accuracy=$correct/${_cases.length} ${perExpected.entries.map((e) => '${e.key}=${e.value[0]}/${e.value[1]}').join(' ')}');
    await model.close();
  }, timeout: const Timeout(Duration(minutes: 60)));
}
