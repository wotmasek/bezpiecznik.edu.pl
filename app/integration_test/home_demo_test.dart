import 'dart:async';

import 'package:bezpiecznik/app_router.dart';
import 'package:bezpiecznik/czat/data/chat_store.dart';
import 'package:bezpiecznik/main.dart';
import 'package:bezpiecznik/mapa/position_provider.dart';
import 'package:bezpiecznik/profil/profile_store.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:integration_test/integration_test.dart';

import 'support/harness.dart';

/// Handoff item 5 on a phone, also the demo video: set home from the profile
/// at the current fix, walk ~800 m away, ask the chat to lead home, follow
/// the guidance on the real map. Location is faked (a moving fix); the map
/// pack, router and screens are the app's own. `DEMO_MARK` lines give cuts.
///   flutter test integration_test/home_demo_test.dart --no-uninstall -d SERIAL
Position _at(double lat, double lon) => Position(
  latitude: lat,
  longitude: lon,
  timestamp: DateTime.now(),
  accuracy: 5,
  altitude: 0,
  altitudeAccuracy: 1,
  heading: 0,
  headingAccuracy: 1,
  speed: 0,
  speedAccuracy: 1,
);

class _MovingGateway implements LocationGateway {
  Position here = _at(53.4285, 14.5528); // home: Szczecin centre
  final _moves = StreamController<Position>.broadcast();

  void moveTo(double lat, double lon) => _moves.add(here = _at(lat, lon));

  @override
  Future<LocationAccess> ensureAccess() async => LocationAccess.granted;

  @override
  Future<Position?> lastKnown() async => here;

  @override
  Stream<Position> positions() async* {
    yield here;
    yield* _moves.stream;
  }

  @override
  Future<bool> openSettings() async => true;

  @override
  Stream<AccessEvent> accessEvents() => const Stream.empty();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  void mark(String name) => debugPrint('DEMO_MARK $name ${DateTime.now().millisecondsSinceEpoch}');

  Future<void> linger(WidgetTester tester, double seconds) async {
    final end = DateTime.now().add(Duration(milliseconds: (seconds * 1000).round()));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('home pin -> "zaprowadź mnie do domu" -> guidance', (tester) async {
    final gps = _MovingGateway();
    // Full phone screen for the recording (the test surface is smaller).
    tester.view.physicalSize = tester.view.display.size;
    tester.view.devicePixelRatio = tester.view.display.devicePixelRatio;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileStoreProvider.overrideWithValue(await onboardedProfileStore()),
          chatStoreProvider.overrideWithValue(ChatStore.inMemory()),
          locationGatewayProvider.overrideWithValue(gps),
        ],
        child: const BezpiecznikApp(),
      ),
    );
    await pumpUntil(tester, find.byKey(const Key('composer-field')));
    final container = ProviderScope.containerOf(tester.element(find.byType(BezpiecznikApp)));
    await linger(tester, 1);

    mark('profile');
    container.read(appRouterProvider).go(profileRoutePath);
    await linger(tester, 2);
    final here = find.byKey(const Key('profile-home-here'));
    await tester.scrollUntilVisible(here, 300, scrollable: find.byType(Scrollable).first);
    await linger(tester, 1.5);
    await tester.tap(here);
    await linger(tester, 3);
    expect((await container.read(profileProvider.future)).home.hasLocation, isTrue);

    mark('walk_away');
    gps.moveTo(53.4213, 14.5528); // ~800 m south of home
    container.read(appRouterProvider).go(chatRoutePath);
    await linger(tester, 2);
    final field = find.byKey(const Key('composer-field'));
    await tester.tap(field);
    await tester.enterText(field, 'Zaprowadź mnie do domu');
    await linger(tester, 1.2);
    await tester.tap(find.byKey(const Key('composer-send')));
    expect(await pumpUntil(tester, find.byKey(const ValueKey('home-card-guide'))), isTrue);
    expect(find.textContaining('kierunek: północ'), findsOneWidget);
    mark('home_card');
    await linger(tester, 4);

    await tester.tap(find.byKey(const ValueKey('home-card-guide')));
    expect(await pumpUntil(tester, find.byKey(const Key('route-bar')), timeout: const Duration(seconds: 40)), isTrue);
    mark('guidance');
    await linger(tester, 6);
    expect(find.text('Do: Dom'), findsOneWidget);
    mark('end');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
