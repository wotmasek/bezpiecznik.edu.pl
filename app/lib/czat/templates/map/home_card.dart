import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app_router.dart' show mapRoutePath;
import '../../../mapa/map_screen.dart' show homeSetHintText;
import '../../../mapa/position_provider.dart';
import '../../../mapa/punkty/geo.dart';
import '../../../profil/profile_store.dart';
import '../../../wspolne/theme/bz_buttons.dart';
import '../../../wspolne/theme/bz_theme.dart';
import 'map_card_view.dart' show distanceLineText;

// Drafted copy (verify:true): the spec has no home target yet (handoff item 5).
const homeCardTitle = 'Droga do domu';
const homeNotSetText = 'Nie znam Twojego domu.';
const homeSetButtonText = 'Ustaw dom na mapie';
const homeGuideButtonText = 'Prowadź do domu';

/// E2 with guidance to the home pin.
const homeRouteLocation = '$mapRoutePath?home=1';

/// E2 waiting for a long-press that sets the home pin.
const setHomeLocation = '$mapRoutePath?sethome=1';

/// "1,2 km w linii prostej · ok. 16 min, kierunek: północny zachód".
String homeDistanceText(double fromLat, double fromLon, double lat, double lon) =>
    '${distanceLineText(haversineM(fromLat, fromLon, lat, lon))}, '
    'kierunek: ${cardinalName(bearingDeg(fromLat, fromLon, lat, lon))}';

/// `map` card body for the `home` target: distance and "Prowadź do domu", or
/// how to set the pin when the profile has none.
class HomeCardBody extends ConsumerWidget {
  const HomeCardBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bz = context.bz;
    final home = ref.watch(profileProvider).value?.home;
    final pos = ref.watch(positionProvider).value;
    void go(String location) {
      FocusManager.instance.primaryFocus?.unfocus();
      context.push(location);
    }

    if (home == null || !home.hasLocation) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(homeNotSetText, style: bz.chat),
          SizedBox(height: bz.space1),
          Text(homeSetHintText, style: bz.caption.copyWith(color: bz.ink200)),
          SizedBox(height: bz.space3),
          BzButton(
            key: const ValueKey('home-card-set'),
            label: homeSetButtonText,
            icon: LucideIcons.mapPin,
            onPressed: () => go(setHomeLocation),
            variant: BzButtonVariant.secondary,
            size: BzButtonSize.lg,
            fullWidth: true,
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pos != null)
          Text(homeDistanceText(pos.latitude, pos.longitude, home.lat!, home.lon!), style: bz.chat),
        SizedBox(height: bz.space3),
        BzButton(
          key: const ValueKey('home-card-guide'),
          label: homeGuideButtonText,
          icon: LucideIcons.navigation2,
          onPressed: () => go(homeRouteLocation),
          variant: BzButtonVariant.primary,
          size: BzButtonSize.lg,
          fullWidth: true,
        ),
      ],
    );
  }
}
