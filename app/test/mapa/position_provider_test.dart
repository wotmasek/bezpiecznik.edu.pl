import 'dart:async';

import 'package:bezpiecznik/mapa/position_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

class _Gateway implements LocationGateway {
  _Gateway(this.access, this.stream);

  final LocationAccess access;
  final Stream<Position> stream;

  @override
  Future<LocationAccess> ensureAccess() async => access;

  @override
  Future<Position?> lastKnown() async => null;

  @override
  Stream<Position> positions() => stream;

  @override
  Future<bool> openSettings() async => true;

  @override
  Stream<AccessEvent> accessEvents() => const Stream.empty();
}

Position _pos(double lat) => Position(
  latitude: lat,
  longitude: 14.5,
  timestamp: DateTime(2026),
  accuracy: 5,
  altitude: 0,
  altitudeAccuracy: 1,
  heading: 90,
  headingAccuracy: 1,
  speed: 0,
  speedAccuracy: 1,
);

void main() {
  test('denied access yields a single null and never reads the stream', () async {
    final c = ProviderContainer(
      overrides: [
        locationGatewayProvider.overrideWithValue(
          _Gateway(LocationAccess.denied, Stream.error(StateError('must not listen'))),
        ),
      ],
    );
    addTearDown(c.dispose);
    c.listen(positionProvider, (_, _) {});
    expect(await c.read(positionProvider.future), isNull);
  });

  test('granted access emits null (no last fix) then each fix; errors become null', () async {
    final controller = StreamController<Position>();
    final c = ProviderContainer(
      overrides: [
        locationGatewayProvider.overrideWithValue(_Gateway(LocationAccess.granted, controller.stream)),
      ],
    );
    addTearDown(c.dispose);
    final seen = <Position?>[];
    c.listen(positionProvider, (_, next) => seen.add(next.value), fireImmediately: false);
    await c.read(positionProvider.future);
    controller.add(_pos(53.4));
    await Future<void>.delayed(Duration.zero);
    controller.addError(StateError('gps off'));
    await Future<void>.delayed(Duration.zero);
    await controller.close();
    expect(seen.map((p) => p?.latitude).toList(), contains(53.4));
    expect(seen.last, isNull);
  });

  test('location settings force the Android LocationManager (no Play services dialog)', () {
    final settings = bezpiecznikLocationSettings();
    expect(settings.forceLocationManager, isTrue);
    expect(settings.toJson()['forceLocationManager'], isTrue);
  });

  test('location switched on while running: access is re-checked and fixes come back (team report)', () async {
    final events = StreamController<AccessEvent>.broadcast();
    final fixes = StreamController<Position>.broadcast();
    final g = _Switchable(events.stream, fixes.stream);
    final c = ProviderContainer(overrides: [locationGatewayProvider.overrideWithValue(g)]);
    addTearDown(c.dispose);
    final seen = <Position?>[];
    c.listen(positionProvider, (_, v) => seen.add(v.value), fireImmediately: true);
    expect(await c.read(locationAccessProvider.future), LocationAccess.serviceOff);
    g.access = LocationAccess.granted;
    events.add(AccessEvent.serviceChanged);
    await Future<void>.delayed(Duration.zero);
    expect(await c.read(locationAccessProvider.future), LocationAccess.granted);
    await Future<void>.delayed(Duration.zero);
    fixes.add(_pos(53.4));
    await Future<void>.delayed(Duration.zero);
    expect(seen.last?.latitude, 53.4);
  });

  test('resume with the permission granted re-checks only when access was not granted', () async {
    final events = StreamController<AccessEvent>.broadcast();
    final g = _Switchable(events.stream, const Stream.empty())..access = LocationAccess.granted;
    final c = ProviderContainer(overrides: [locationGatewayProvider.overrideWithValue(g)]);
    addTearDown(c.dispose);
    c.listen(locationAccessProvider, (_, _) {});
    await c.read(locationAccessProvider.future);
    expect(g.checks, 1);
    events.add(AccessEvent.resumedGranted);
    await Future<void>.delayed(Duration.zero);
    await c.read(locationAccessProvider.future);
    expect(g.checks, 1, reason: 'already granted: no new check, the running stream stays');
  });
}

class _Switchable implements LocationGateway {
  _Switchable(this.events, this.fixes);

  final Stream<AccessEvent> events;
  final Stream<Position> fixes;
  LocationAccess access = LocationAccess.serviceOff;
  int checks = 0;

  @override
  Future<LocationAccess> ensureAccess() async {
    checks++;
    return access;
  }

  @override
  Future<Position?> lastKnown() async => null;

  @override
  Stream<Position> positions() => fixes;

  @override
  Future<bool> openSettings() async => true;

  @override
  Stream<AccessEvent> accessEvents() => events;
}
