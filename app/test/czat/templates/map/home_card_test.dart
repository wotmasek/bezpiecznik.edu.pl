import 'package:bezpiecznik/czat/templates/map/home_card.dart';
import 'package:bezpiecznik/czat/templates/map/map_card_view.dart';
import 'package:bezpiecznik/mapa/position_provider.dart';
import 'package:bezpiecznik/profil/profile_model.dart';
import 'package:bezpiecznik/profil/profile_store.dart';
import 'package:bezpiecznik/wspolne/theme/bz_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'map_card_view_test.dart' show pos;

class _Profile extends ProfileNotifier {
  _Profile(this.p);
  final HouseholdProfile p;
  @override
  Future<HouseholdProfile> build() async => p;
}

Future<List<String>> pump(WidgetTester tester, Home home) async {
  final visited = <String>[];
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (c, s) => const Scaffold(body: MapCardView(target: 'home'))),
    GoRoute(path: '/mapa', builder: (c, s) {
      visited.add(s.uri.toString());
      return const Scaffold(body: Text('map screen'));
    }),
  ]);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      profileProvider.overrideWith(() => _Profile(HouseholdProfile(home: home))),
      positionProvider.overrideWith((ref) => Stream.value(pos())),
    ],
    child: MaterialApp.router(theme: buildBzTheme(), routerConfig: router),
  ));
  await tester.pump();
  await tester.pump();
  return visited;
}

void main() {
  testWidgets('no pin: says so and opens the map to set it', (t) async {
    final visited = await pump(t, const Home(floor: 0));
    expect(find.text(homeNotSetText), findsOneWidget);
    await t.tap(find.text(homeSetButtonText));
    await t.pumpAndSettle();
    expect(visited, [setHomeLocation]);
  });

  testWidgets('pin set: distance, direction and guidance home', (t) async {
    final visited = await pump(t, const Home(lat: 53.43, lon: 14.55));
    expect(find.textContaining('w linii prostej'), findsOneWidget);
    expect(find.textContaining('kierunek: północ'), findsOneWidget);
    await t.tap(find.text(homeGuideButtonText));
    await t.pumpAndSettle();
    expect(visited, [homeRouteLocation]);
  });

  test('home pin round-trips and stays out of the prompt', () {
    const p = HouseholdProfile(home: Home(floor: 2, lat: 53.4, lon: 14.5));
    final back = HouseholdProfile.fromJson(p.toJson());
    expect((back.home.lat, back.home.lon), (53.4, 14.5));
    expect(p.toPromptContext(), isNot(contains('53.4')));
    expect(const Home(lat: 1, lon: 2).isEmpty, isFalse);
  });
}
