import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show SelectableText;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/api.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/features/admin/tokens_repository.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart';
import 'package:novelist_app/features/novels/novels_repository.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

String roleName(AppLocalizations l10n, Role role) => switch (role) {
  Role.owner => l10n.roleOwner,
  Role.editor => l10n.roleEditor,
  Role.viewer => l10n.roleViewer,
};

/// Makes a token, or a pairing code for a device, from one form.
Future<void> showTokenForm(BuildContext context, {required bool pairing}) =>
    showShadDialog<void>(
      context: context,
      builder: (_) => _TokenForm(pairing: pairing),
    );

class _TokenForm extends ConsumerStatefulWidget {
  const _TokenForm({required this.pairing});

  final bool pairing;

  @override
  ConsumerState<_TokenForm> createState() => _TokenFormState();
}

class _TokenFormState extends ConsumerState<_TokenForm> {
  final _name = TextEditingController();
  final _days = TextEditingController();
  Role _role = Role.editor;
  bool _adult = false;
  bool _tried = false;
  bool _busy = false;
  AppError? _error;

  @override
  void dispose() {
    _name.dispose();
    _days.dispose();
    super.dispose();
  }

  /// The days typed: null when empty, -1 when not a whole number in range.
  int? get _expiry {
    final typed = _days.text.trim();
    if (typed.isEmpty) return null;
    final number = int.tryParse(typed);
    return number != null && number >= 1 && number <= 3650 ? number : -1;
  }

  Future<void> _make() async {
    setState(() {
      _tried = true;
      _error = null;
    });
    final name = _name.text.trim();
    final days = _expiry;
    if (name.isEmpty || name.length > 80 || days == -1) return;
    setState(() => _busy = true);
    final repo = ref.read(tokensRepositoryProvider)!;
    try {
      if (widget.pairing) {
        final code = await repo.pair(
          name: name,
          role: _role,
          expiresInDays: days,
          adultContent: _adult,
        );
        if (!mounted) return;
        Navigator.of(context).pop();
        await showShadDialog<void>(
          context: context,
          builder: (_) => PairingDialog(code: code),
        );
      } else {
        final token = await repo.create(
          name: name,
          role: _role,
          expiresInDays: days,
          adultContent: _adult,
        );
        ref.invalidate(tokensProvider);
        if (!mounted) return;
        Navigator.of(context).pop();
        await showShadDialog<void>(
          context: context,
          builder: (_) => SecretDialog(secret: token.token),
        );
      }
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final adultOn =
        ref.watch(serverInfoProvider).value?.features['adult_content'] == true;
    final name = _name.text.trim();
    return ShadDialog(
      title: Text(widget.pairing ? l10n.tokenPair : l10n.tokenNew),
      constraints: const BoxConstraints(maxWidth: 520),
      scrollable: true,
      actions: [
        ShadButton.ghost(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ShadButton(
          onPressed: _busy ? null : _make,
          child: Text(widget.pairing ? l10n.tokenPair : l10n.tokenNew),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.pairing) ...[
            Text(l10n.pairHint, style: theme.textTheme.muted),
            const SizedBox(height: 12),
          ],
          Text(l10n.tokenName, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadInput(
            controller: _name,
            placeholder: Text(l10n.tokenNameHint),
            onChanged: (_) => setState(() {}),
          ),
          if (_tried && (name.isEmpty || name.length > 80))
            ProblemLine(l10n.tokenNameRequired),
          const SizedBox(height: 12),
          Text(l10n.tokenRole, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadSelect<Role>(
            key: const ValueKey('token-role'),
            minWidth: 200,
            initialValue: _role,
            onChanged: (v) => setState(() => _role = v ?? _role),
            selectedOptionBuilder: (context, v) => Text(roleName(l10n, v)),
            options: [
              for (final role in Role.values)
                ShadOption(value: role, child: Text(roleName(l10n, role))),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.tokenExpiry, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadInput(
            controller: _days,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          if (_expiry == -1) ProblemLine(l10n.tokenExpiryInvalid),
          if (adultOn) ...[
            const SizedBox(height: 12),
            ShadCheckbox(
              value: _adult,
              onChanged: (v) => setState(() => _adult = v),
              label: Text(l10n.tokenAdultOption),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
          ],
        ],
      ),
    );
  }
}

/// The secret of a new token, shown once.
class SecretDialog extends StatefulWidget {
  const SecretDialog({super.key, required this.secret});

  final String secret;

  @override
  State<SecretDialog> createState() => _SecretDialogState();
}

class _SecretDialogState extends State<SecretDialog> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    return ShadDialog(
      title: Text(l10n.tokenSecretTitle),
      constraints: const BoxConstraints(maxWidth: 520),
      actions: [
        ShadButton.outline(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: widget.secret));
            if (mounted) setState(() => _copied = true);
          },
          child: Text(_copied ? l10n.tokenCopied : l10n.tokenCopy),
        ),
        ShadButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.tokenSecretHint, style: theme.textTheme.muted),
          const SizedBox(height: 12),
          SelectableText(widget.secret, style: theme.textTheme.small),
        ],
      ),
    );
  }
}

/// A pairing code, with a QR code that holds the server and the code.
class PairingDialog extends ConsumerWidget {
  const PairingDialog({super.key, required this.code});

  final PairingCreated code;

  /// What the QR code holds: the link a device opens to sign in.
  static String link(String server, String code) =>
      'novelist://pair?server=${Uri.encodeQueryComponent(server)}'
      '&code=${Uri.encodeQueryComponent(code)}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final session = ref.watch(sessionProvider).value;
    final server = session is SignedIn ? session.profile.url : '';
    final locale = Localizations.localeOf(context).toString();
    return ShadDialog(
      title: Text(l10n.pairTitle),
      constraints: const BoxConstraints(maxWidth: 520),
      scrollable: true,
      actions: [
        ShadButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(l10n.pairCode, style: theme.textTheme.small),
          const SizedBox(height: 4),
          SelectableText(code.code, style: theme.textTheme.h2),
          const SizedBox(height: 4),
          Text(
            l10n.pairExpires(formatDateTime(code.expiresAt, locale)),
            style: theme.textTheme.muted,
          ),
          const SizedBox(height: 12),
          // Dark on white, whatever the theme: a reader needs the contrast.
          QrImageView(
            key: ValueKey(link(server, code.code)),
            data: link(server, code.code),
            size: 200,
            backgroundColor: const Color(0xFFFFFFFF),
            eyeStyle: const QrEyeStyle(color: Color(0xFF000000)),
            dataModuleStyle: const QrDataModuleStyle(color: Color(0xFF000000)),
            semanticsLabel: l10n.pairQr,
          ),
        ],
      ),
    );
  }
}

/// Which novels a token reaches, and as what.
Future<void> showGrants(BuildContext context, TokenView token) =>
    showShadDialog<void>(
      context: context,
      builder: (_) => _Grants(token: token),
    );

class _Grants extends ConsumerStatefulWidget {
  const _Grants({required this.token});

  final TokenView token;

  @override
  ConsumerState<_Grants> createState() => _GrantsState();
}

class _GrantsState extends ConsumerState<_Grants> {
  late final Map<String, Role> _grants = {
    for (final e in widget.token.grants.entries) e.key: Role.fromApi(e.value),
  };
  String? _novel;
  Role _role = Role.editor;
  bool _busy = false;
  AppError? _error;

  Future<void> _run(Future<void> Function() change) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await change();
      ref.invalidate(tokensProvider);
    } on AppError catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final repo = ref.read(tokensRepositoryProvider)!;
    final novels = ref.watch(novelsProvider).value ?? const <NovelView>[];
    final titles = {for (final n in novels) n.id: n.title};
    final free = [
      for (final n in novels)
        if (!_grants.containsKey(n.id)) n,
    ];
    final tokenId = widget.token.id;
    return ShadDialog(
      title: Text('${l10n.grantsTitle}: ${widget.token.name}'),
      constraints: const BoxConstraints(maxWidth: 560),
      scrollable: true,
      actions: [
        ShadButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (Role.fromApi(widget.token.role) == Role.owner)
            Text(l10n.grantsAll, style: theme.textTheme.muted)
          else ...[
            if (_grants.isEmpty)
              Text(l10n.grantsNone, style: theme.textTheme.muted),
            for (final entry in _grants.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      titles[entry.key] ?? entry.key,
                      style: theme.textTheme.small,
                    ),
                    ShadSelect<Role>(
                      key: ValueKey('grant-${entry.key}'),
                      minWidth: 130,
                      initialValue: entry.value,
                      onChanged: _busy
                          ? null
                          : (v) {
                              if (v == null) return;
                              _run(() async {
                                await repo.grant(tokenId, entry.key, v);
                                setState(() => _grants[entry.key] = v);
                              });
                            },
                      selectedOptionBuilder: (context, v) =>
                          Text(roleName(l10n, v)),
                      options: [
                        for (final role in Role.values)
                          ShadOption(
                            value: role,
                            child: Text(roleName(l10n, role)),
                          ),
                      ],
                    ),
                    ShadButton.ghost(
                      size: ShadButtonSize.sm,
                      onPressed: _busy
                          ? null
                          : () => _run(() async {
                              await repo.ungrant(tokenId, entry.key);
                              setState(() => _grants.remove(entry.key));
                            }),
                      child: Text(l10n.grantRemove),
                    ),
                  ],
                ),
              ),
            if (free.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(l10n.grantNovel, style: theme.textTheme.small),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ShadSelect<String>(
                    key: const ValueKey('grant-novel'),
                    minWidth: 220,
                    placeholder: Text(l10n.grantNovel),
                    onChanged: (v) => setState(() => _novel = v),
                    selectedOptionBuilder: (context, v) => Text(titles[v] ?? v),
                    options: [
                      for (final n in free)
                        ShadOption(value: n.id, child: Text(n.title)),
                    ],
                  ),
                  ShadSelect<Role>(
                    key: const ValueKey('grant-new-role'),
                    minWidth: 130,
                    initialValue: _role,
                    onChanged: (v) => setState(() => _role = v ?? _role),
                    selectedOptionBuilder: (context, v) =>
                        Text(roleName(l10n, v)),
                    options: [
                      for (final role in Role.values)
                        ShadOption(
                          value: role,
                          child: Text(roleName(l10n, role)),
                        ),
                    ],
                  ),
                  ShadButton(
                    size: ShadButtonSize.sm,
                    onPressed: _busy || _novel == null
                        ? null
                        : () => _run(() async {
                            final id = _novel!;
                            await repo.grant(tokenId, id, _role);
                            setState(() {
                              _grants[id] = _role;
                              _novel = null;
                            });
                          }),
                    child: Text(l10n.grantAdd),
                  ),
                ],
              ),
            ],
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
          ],
        ],
      ),
    );
  }
}
