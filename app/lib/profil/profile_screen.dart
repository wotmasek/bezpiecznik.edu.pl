import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../czat/templates/map/home_card.dart' show homeSetButtonText, setHomeLocation;
import '../mapa/map_screen.dart' show homeSavedText;
import '../mapa/position_provider.dart';

import '../wspolne/theme/bz_buttons.dart';
import '../wspolne/theme/bz_theme.dart';
import '../wspolne/theme/top_fade.dart';
import 'profile_form.dart';
import 'profile_model.dart';
import 'profile_store.dart';
import 'section_card.dart';

// Drafted copy (verify:true).
const homePinTitle = 'Dom na mapie';
const homePinSetText = 'Ustawiony. W czacie napisz „zaprowadź mnie do domu”.';
const homePinUnsetText = 'Nieustawiony. Na mapie przytrzymaj palec w miejscu domu.';
const homePinChangeText = 'Zmień na mapie';
const homeHereText = 'Jestem w domu: zapisz tę pozycję';

/// E4 `edit`: autosave 500 ms after the last valid change, "Zapisano" toast.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Timer? _debounce;
  HouseholdProfile? _pending;
  late final ProfileNotifier _notifier = ref.read(profileProvider.notifier);
  late final ScaffoldMessengerState _messenger = ScaffoldMessenger.of(context);

  void _onChanged(HouseholdProfile p) {
    _pending = p;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _flush);
  }

  Future<void> _flush() async {
    final p = _pending;
    if (p == null) return;
    _pending = null;
    try {
      await _notifier.save(p);
      _messenger.showSnackBar(
        const SnackBar(
          content: Text('Zapisano'),
          duration: Duration(seconds: 1),
        ),
      );
    } catch (_) {
      _messenger.showSnackBar(
        const SnackBar(
          content: Text('Nie udało się zapisać. Spróbuj ponownie.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    if (_pending != null) unawaited(_flush());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bz = context.bz;
    final profile = ref.watch(profileProvider);
    return Scaffold(
      backgroundColor: bz.bg000,
      body: Stack(
        children: [
          SafeArea(
            child: profile.when(
              loading: () =>
                  Center(child: BzSpinner(color: bz.ink200, size: 24)),
              error: (_, _) => Center(
                child: Padding(
                  padding: EdgeInsets.all(bz.space4),
                  child: Text(
                    'Nie mogę odczytać profilu. Możesz utworzyć go od nowa.',
                    textAlign: TextAlign.center,
                    style: bz.chat.copyWith(color: bz.ink200),
                  ),
                ),
              ),
              data: (p) => ListView(
                padding: EdgeInsets.fromLTRB(
                  bz.space4,
                  96,
                  bz.space4,
                  bz.space6,
                ),
                children: [
                  Text('Profil domu', style: bz.title),
                  SizedBox(height: bz.space2),
                  Text(
                    'Zostaje w telefonie. Wysyłasz go tylko ty, np. SMS-em do bliskich. Nie ma konta ani serwera.',
                    style: bz.caption.copyWith(color: bz.ink200),
                  ),
                  if (p.isEmpty) ...[
                    SizedBox(height: bz.space2),
                    Text(
                      'Profil jest pusty. Uzupełnij go, żeby odpowiedzi dotyczyły twojej rodziny.',
                      style: bz.caption.copyWith(color: bz.ink200),
                    ),
                  ],
                  SizedBox(height: bz.space2),
                  ProfileForm(initial: p, onChanged: _onChanged),
                  SizedBox(height: bz.space4),
                  // Handoff item 5: the pin lives in the profile but is set
                  // on the map (long-press), so the chat can lead home.
                  SectionCard(
                    title: homePinTitle,
                    icon: LucideIcons.house,
                    children: [
                      Text(
                        p.home.hasLocation ? homePinSetText : homePinUnsetText,
                        style: bz.caption.copyWith(color: bz.ink200),
                      ),
                      SizedBox(height: bz.space3),
                      if (ref.watch(positionProvider).value case final here?) ...[
                        BzButton(
                          key: const Key('profile-home-here'),
                          label: homeHereText,
                          icon: LucideIcons.house,
                          onPressed: () async {
                            await ref.read(profileProvider.notifier).setHome(here.latitude, here.longitude);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(homeSavedText)));
                            }
                          },
                          variant: BzButtonVariant.secondary,
                          size: BzButtonSize.md,
                        ),
                        SizedBox(height: bz.space2),
                      ],
                      BzButton(
                        key: const Key('profile-home-pin'),
                        label: p.home.hasLocation ? homePinChangeText : homeSetButtonText,
                        icon: LucideIcons.mapPin,
                        onPressed: () => context.push(setHomeLocation),
                        variant: BzButtonVariant.secondary,
                        size: BzButtonSize.md,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const TopFade(),
        ],
      ),
    );
  }
}
