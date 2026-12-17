import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:novelist_app/core/locale.dart';
import 'package:novelist_app/core/preferences.dart';
import 'package:novelist_app/design/pressable.dart';
import 'package:novelist_app/design/accent.dart';
import 'package:novelist_app/design/theme_settings.dart';
import 'package:novelist_app/features/adult/adult.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// How the app looks, its language, the servers on this device, and what
/// version everything is.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.settingsTitle, style: theme.textTheme.h2),
              const SizedBox(height: 24),
              _Section(title: l10n.appearanceTitle, child: const _Appearance()),
              _Section(title: l10n.languageTitle, child: const _Language()),
              if (ref.watch(adultAvailableProvider) ||
                  ref.watch(adultPrefsProvider).hide)
                _Section(
                  title: l10n.adultSettingsTitle,
                  child: const _AdultSettings(),
                ),
              _Section(title: l10n.serversTitle, child: const _Servers()),
              _Section(title: l10n.aboutTitle, child: const _About()),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: theme.textTheme.h4),
          const SizedBox(height: 12),
          Container(height: 1, color: theme.colorScheme.border),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.small),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in options.entries)
              (entry.key == value ? ShadButton.new : ShadButton.outline)(
                size: ShadButtonSize.sm,
                onPressed: () => onChanged(entry.key),
                child: Text(entry.value),
              ),
          ],
        ),
      ],
    );
  }
}

class _Appearance extends ConsumerStatefulWidget {
  const _Appearance();

  @override
  ConsumerState<_Appearance> createState() => _AppearanceState();
}

class _AppearanceState extends ConsumerState<_Appearance> {
  final _hex = TextEditingController();
  bool _hexInvalid = false;

  @override
  void initState() {
    super.initState();
    final accent = ref.read(themeSettingsProvider).accent;
    if (accent.kind == AccentKind.custom) _hex.text = hexOf(accent.custom!);
  }

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  String _presetName(AppLocalizations l10n, String name) => switch (name) {
    'blue' => l10n.accentBlue,
    'gray' => l10n.accentGray,
    'green' => l10n.accentGreen,
    'neutral' => l10n.accentNeutral,
    'orange' => l10n.accentOrange,
    'red' => l10n.accentRed,
    'rose' => l10n.accentRose,
    'slate' => l10n.accentSlate,
    'stone' => l10n.accentStone,
    'violet' => l10n.accentViolet,
    'yellow' => l10n.accentYellow,
    _ => l10n.accentZinc,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final settings = ref.watch(themeSettingsProvider);
    final notifier = ref.read(themeSettingsProvider.notifier);
    final systemAccent = ref.watch(systemAccentProvider);
    final brightness = ShadTheme.of(context).brightness;
    final custom = settings.accent.kind == AccentKind.custom
        ? settings.accent.custom
        : null;
    final adjusted =
        custom != null && accentScheme(brightness, custom).primary != custom;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Choice<ThemeMode>(
          label: l10n.themeTitle,
          value: settings.mode,
          options: {
            ThemeMode.system: l10n.modeSystem,
            ThemeMode.light: l10n.modeLight,
            ThemeMode.dark: l10n.modeDark,
          },
          onChanged: notifier.setMode,
        ),
        const SizedBox(height: 20),
        Text(l10n.accentTitle, style: theme.textTheme.small),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in {
              AccentChoice.system: l10n.accentSystem,
              AccentChoice.monochrome: l10n.accentMonochrome,
            }.entries)
              (settings.accent == entry.key
                  ? ShadButton.new
                  : ShadButton.outline)(
                size: ShadButtonSize.sm,
                onPressed: () => notifier.setAccent(entry.key),
                child: Text(entry.value),
              ),
            (custom != null ? ShadButton.new : ShadButton.outline)(
              size: ShadButtonSize.sm,
              onPressed: () {
                final parsed = parseHex(_hex.text);
                if (parsed != null) {
                  notifier.setAccent(AccentChoice.custom(parsed));
                }
              },
              child: Text(l10n.accentCustom),
            ),
          ],
        ),
        if (settings.accent == AccentChoice.system && systemAccent == null) ...[
          const SizedBox(height: 8),
          Text(l10n.accentNoSystem, style: theme.textTheme.muted),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final name in presetNames)
              _Swatch(
                color: ShadColorScheme.fromName(
                  name,
                  brightness: brightness,
                ).primary,
                label: _presetName(l10n, name),
                selected: settings.accent == AccentChoice.preset(name),
                onTap: () => notifier.setAccent(AccentChoice.preset(name)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.accentHexLabel, style: theme.textTheme.small),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: ShadInput(
            controller: _hex,
            placeholder: const Text('7C3AED'),
            onChanged: (text) {
              final parsed = parseHex(text);
              setState(
                () => _hexInvalid = text.trim().isNotEmpty && parsed == null,
              );
              if (parsed != null) {
                notifier.setAccent(AccentChoice.custom(parsed));
              }
            },
          ),
        ),
        if (_hexInvalid) ...[
          const SizedBox(height: 6),
          Text(
            l10n.accentHexInvalid,
            style: theme.textTheme.small.copyWith(
              color: theme.colorScheme.destructive,
            ),
          ),
        ],
        if (adjusted) ...[
          const SizedBox(height: 6),
          Text(l10n.accentAdjusted, style: theme.textTheme.muted),
        ],
        const SizedBox(height: 20),
        _Choice<Density>(
          label: l10n.densityTitle,
          value: settings.density,
          options: {
            Density.comfortable: l10n.densityComfortable,
            Density.compact: l10n.densityCompact,
          },
          onChanged: notifier.setDensity,
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return ShadTooltip(
      builder: (_) => Text(label),
      child: Pressable(
        label: label,
        selected: selected,
        radius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? theme.colorScheme.foreground
                  : theme.colorScheme.border,
              width: selected ? 3 : 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _Language extends ConsumerWidget {
  const _Language();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return _Choice<LocaleChoice>(
      label: l10n.languageTitle,
      value: ref.watch(localeProvider),
      options: {
        LocaleChoice.system: l10n.languageSystem,
        LocaleChoice.english: l10n.languageEnglish,
        LocaleChoice.bangla: l10n.languageBangla,
      },
      onChanged: ref.read(localeProvider.notifier).set,
    );
  }
}

class _Servers extends ConsumerWidget {
  const _Servers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final session = ref.watch(sessionProvider).value;
    final current = session is SignedIn ? session.profile.id : null;
    final profiles = ref.watch(profilesRepositoryProvider).all();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final profile in profiles)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: theme.textTheme.small),
                Text(profile.url, style: theme.textTheme.muted),
                const SizedBox(height: 4),
                // A Wrap, so big text moves the button down instead of off the side.
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (profile.id == current)
                      ShadBadge(child: Text(l10n.serverInUse)),
                    ShadButton.ghost(
                      size: ShadButtonSize.sm,
                      onPressed: () async {
                        await ref
                            .read(sessionProvider.notifier)
                            .forgetServer(profile.id);
                      },
                      child: Text(l10n.forgetServer),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _About extends ConsumerWidget {
  const _About();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    return Text(
      l10n.appVersionLine(ref.watch(appVersionProvider)),
      style: theme.textTheme.muted,
    );
  }
}

class _AdultSettings extends ConsumerWidget {
  const _AdultSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final hide = ref.watch(adultPrefsProvider).hide;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShadSwitch(
          value: hide,
          onChanged: (v) => ref.read(adultPrefsProvider.notifier).setHide(v),
          label: Text(l10n.adultHideLabel),
        ),
        const SizedBox(height: 4),
        Text(l10n.adultHideNote, style: theme.textTheme.muted),
      ],
    );
  }
}
