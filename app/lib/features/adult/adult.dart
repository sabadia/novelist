import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/preferences.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Whether this app, on this server, with this token, may make and edit
/// explicit novels: the server has the feature on and its owner has allowed
/// the token. Anything less and the screens for it are not shown at all.
final adultAvailableProvider = Provider<bool>((ref) {
  final info = ref.watch(serverInfoProvider).value;
  final session = ref.watch(sessionProvider).value;
  if (info?.features['adult_content'] != true) return false;
  return session is SignedIn && session.identity.adultContent;
});

const _confirmedKey = 'adult.confirmed';
const _hideKey = 'adult.hide';

/// Choices about explicit novels, kept on this device only.
class AdultPrefs {
  const AdultPrefs({this.confirmed = false, this.hide = false});

  /// The person said they are an adult, once, on this device.
  final bool confirmed;

  /// Leave explicit novels out of the library list.
  final bool hide;
}

class AdultPrefsNotifier extends Notifier<AdultPrefs> {
  @override
  AdultPrefs build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return AdultPrefs(
      confirmed: prefs.getBool(_confirmedKey) ?? false,
      hide: prefs.getBool(_hideKey) ?? false,
    );
  }

  Future<void> confirm() async {
    await ref.read(sharedPreferencesProvider).setBool(_confirmedKey, true);
    state = AdultPrefs(confirmed: true, hide: state.hide);
  }

  Future<void> setHide(bool hide) async {
    await ref.read(sharedPreferencesProvider).setBool(_hideKey, hide);
    state = AdultPrefs(confirmed: state.confirmed, hide: hide);
  }
}

final adultPrefsProvider = NotifierProvider<AdultPrefsNotifier, AdultPrefs>(
  AdultPrefsNotifier.new,
);

/// Asks, once on this device, whether the person is an adult. True when they
/// are (now or before); false when they decline.
Future<bool> confirmAdult(BuildContext context, WidgetRef ref) async {
  if (ref.read(adultPrefsProvider).confirmed) return true;
  final l10n = context.l10n;
  final yes = await showShadDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => ShadDialog.alert(
      title: Text(l10n.adultConfirmTitle),
      description: Text(l10n.adultConfirmBody),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        ShadButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.adultConfirmYes),
        ),
      ],
    ),
  );
  if (yes != true) return false;
  await ref.read(adultPrefsProvider.notifier).confirm();
  return true;
}
