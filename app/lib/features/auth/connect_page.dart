import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/core/preferences.dart';
import 'package:novelist_app/features/auth/server_check.dart';
import 'package:novelist_app/features/auth/server_profile.dart';
import 'package:novelist_app/features/auth/session.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Pick a server, check it, and sign in to it.
class ConnectPage extends ConsumerStatefulWidget {
  const ConnectPage({super.key});

  @override
  ConsumerState<ConnectPage> createState() => _ConnectPageState();
}

class _ConnectPageState extends ConsumerState<ConnectPage> {
  final _url = TextEditingController();
  final _name = TextEditingController();
  final _token = TextEditingController();
  final _code = TextEditingController();

  ServerCheck? _check;
  ServerUrlResult? _normalized;
  ServerUrlProblem? _urlProblem;
  bool _checking = false;
  bool _signingIn = false;
  AppError? _signInError;
  String? _fieldMessage;
  String _method = 'token';
  late bool _remember = !kIsWeb;
  ServerProfile? _existing;

  @override
  void initState() {
    super.initState();
    final session = ref.read(sessionProvider).value;
    final saved = session is SignedOut ? session.profile : null;
    if (saved != null) {
      _existing = saved;
      _url.text = saved.url;
      _name.text = saved.name;
    } else if (kIsWeb && kReleaseMode) {
      // Served by the API itself: the server is the page's own address.
      _url.text = Uri.base.origin;
    }
  }

  @override
  void dispose() {
    _url.dispose();
    _name.dispose();
    _token.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _runCheck() async {
    final result = normalizeServerUrl(_url.text);
    setState(() {
      _normalized = result;
      _urlProblem = result.problem;
      _check = null;
      _signInError = null;
    });
    if (result.uri == null) return;
    setState(() => _checking = true);
    final check = await checkServer(
      result.text!,
      appVersion: ref.read(appVersionProvider),
      adapter: ref.read(httpAdapterProvider),
    );
    if (!mounted) return;
    setState(() {
      _check = check;
      _checking = false;
    });
  }

  ServerProfile _profileFor(String url) {
    final matching = ref
        .read(profilesRepositoryProvider)
        .all()
        .where((p) => p.url == url)
        .firstOrNull;
    final name = _name.text.trim().isEmpty
        ? Uri.parse(url).host
        : _name.text.trim();
    final id =
        matching?.id ??
        _existing?.id ??
        DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    return ServerProfile(id: id, name: name, url: url);
  }

  Future<void> _signIn() async {
    final l10n = context.l10n;
    final url = _normalized?.text;
    if (url == null) return;
    setState(() {
      _fieldMessage = null;
      _signInError = null;
    });
    if (_method == 'token' && _token.text.trim().isEmpty) {
      setState(() => _fieldMessage = l10n.tokenEmpty);
      return;
    }
    if (_method == 'pairing') {
      final code = _code.text.replaceAll(RegExp(r'[\s-]'), '');
      if (code.isEmpty) {
        setState(() => _fieldMessage = l10n.pairingEmpty);
        return;
      }
      if (code.length != 10) {
        setState(() => _fieldMessage = l10n.pairingShape);
        return;
      }
    }
    setState(() => _signingIn = true);
    final notifier = ref.read(sessionProvider.notifier);
    try {
      final profile = _profileFor(url);
      if (_method == 'token') {
        await notifier.signInWithToken(
          profile,
          _token.text,
          remember: _remember,
        );
      } else {
        await notifier.signInWithPairingCode(
          profile,
          _code.text,
          remember: _remember,
        );
      }
    } on AppError catch (error) {
      if (mounted) setState(() => _signInError = error);
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final session = ref.watch(sessionProvider).value;
    final profiles = ref.watch(profilesRepositoryProvider).all();
    final signedOut = session is SignedOut ? session : null;
    final check = _check;

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.appName, style: theme.textTheme.small),
                  const SizedBox(height: 4),
                  Text(l10n.connectTitle, style: theme.textTheme.h2),
                  const SizedBox(height: 8),
                  Text(l10n.connectIntro, style: theme.textTheme.muted),
                  const SizedBox(height: 20),
                  if (signedOut?.reason == SignedOutReason.tokenRejected) ...[
                    ShadAlert.destructive(
                      description: Text(l10n.signedOutTokenRejected),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (signedOut?.reason ==
                      SignedOutReason.serverUnavailable) ...[
                    ShadAlert(
                      description: Text(
                        l10n.signedOutServerUnavailable(
                          signedOut!.profile?.name ?? '',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (profiles.isNotEmpty) ...[
                    Text(l10n.savedServers, style: theme.textTheme.small),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final profile in profiles)
                          ShadButton.outline(
                            size: ShadButtonSize.sm,
                            onPressed: () {
                              _url.text = profile.url;
                              _name.text = profile.name;
                              _existing = profile;
                              _runCheck();
                            },
                            child: Text(profile.name),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                  Text(l10n.serverAddress, style: theme.textTheme.small),
                  const SizedBox(height: 6),
                  ShadInput(
                    controller: _url,
                    placeholder: Text(l10n.serverAddressHint),
                    keyboardType: TextInputType.url,
                    autofillHints: const [AutofillHints.url],
                    onSubmitted: (_) => _runCheck(),
                  ),
                  if (_urlProblem != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _urlProblemText(l10n, _urlProblem!),
                      style: theme.textTheme.small.copyWith(
                        color: theme.colorScheme.destructive,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(l10n.serverNameLabel, style: theme.textTheme.small),
                  const SizedBox(height: 6),
                  ShadInput(controller: _name),
                  const SizedBox(height: 16),
                  ShadButton(
                    onPressed: _checking ? null : _runCheck,
                    child: Text(_checking ? l10n.checking : l10n.checkServer),
                  ),
                  if (_normalized?.insecure ?? false) ...[
                    const SizedBox(height: 12),
                    ShadAlert.destructive(description: Text(l10n.urlInsecure)),
                  ],
                  if (check != null) ...[
                    const SizedBox(height: 16),
                    _CheckResult(check: check),
                  ],
                  if (check != null && check.usable) ...[
                    const SizedBox(height: 24),
                    _signInSection(context),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _signInSection(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShadTabs<String>(
          value: _method,
          onChanged: (value) => setState(() {
            _method = value;
            _fieldMessage = null;
            _signInError = null;
          }),
          tabs: [
            ShadTab(
              value: 'token',
              content: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.tokenLabel, style: theme.textTheme.small),
                    const SizedBox(height: 6),
                    ShadInput(
                      controller: _token,
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _signIn(),
                    ),
                    const SizedBox(height: 6),
                    Text(l10n.tokenHint, style: theme.textTheme.muted),
                  ],
                ),
              ),
              child: Text(l10n.signInWithToken),
            ),
            ShadTab(
              value: 'pairing',
              content: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.pairingLabel, style: theme.textTheme.small),
                    const SizedBox(height: 6),
                    ShadInput(
                      controller: _code,
                      textCapitalization: TextCapitalization.characters,
                      onSubmitted: (_) => _signIn(),
                    ),
                    const SizedBox(height: 6),
                    Text(l10n.pairingHint, style: theme.textTheme.muted),
                  ],
                ),
              ),
              child: Text(l10n.signInWithPairing),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ShadSwitch(
          value: _remember,
          onChanged: (value) => setState(() => _remember = value),
          label: Text(l10n.rememberOnDevice),
        ),
        if (kIsWeb && _remember) ...[
          const SizedBox(height: 6),
          Text(l10n.rememberWebWarning, style: theme.textTheme.muted),
        ],
        if (_fieldMessage != null) ...[
          const SizedBox(height: 12),
          Text(
            _fieldMessage!,
            style: theme.textTheme.small.copyWith(
              color: theme.colorScheme.destructive,
            ),
          ),
        ],
        if (_signInError != null) ...[
          const SizedBox(height: 12),
          ShadAlert.destructive(
            description: Text(errorText(l10n, _signInError!)),
          ),
        ],
        const SizedBox(height: 16),
        ShadButton(
          onPressed: _signingIn ? null : _signIn,
          child: Text(_signingIn ? l10n.signingIn : l10n.signIn),
        ),
      ],
    );
  }
}

String _urlProblemText(AppLocalizations l10n, ServerUrlProblem problem) =>
    switch (problem) {
      ServerUrlProblem.empty => l10n.urlEmpty,
      ServerUrlProblem.unsupportedScheme => l10n.urlBadScheme,
      ServerUrlProblem.noHost => l10n.urlNoHost,
      ServerUrlProblem.malformed => l10n.urlMalformed,
    };

/// What a check found: reachable and compatible, or exactly why not.
class _CheckResult extends StatelessWidget {
  const _CheckResult({required this.check});

  final ServerCheck check;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = check.error;
    if (error != null) {
      return ShadAlert.destructive(description: Text(errorText(l10n, error)));
    }
    final info = check.info;
    final lines = <Widget>[
      ShadAlert(
        description: Text(
          info == null ? l10n.checkOkNoVersion : l10n.checkOk(info.version),
        ),
      ),
    ];
    if (!check.ready) {
      lines.add(
        ShadAlert.destructive(
          description: Text(
            l10n.checkNotReady(check.notReadyReasons.join(', ')),
          ),
        ),
      );
    }
    final compat = switch (check.compatibility) {
      Compatibility.appTooOld => l10n.compatAppTooOld(info!.app.minVersion),
      Compatibility.appNewerThanServer => l10n.compatAppNewer,
      Compatibility.differentApi => l10n.compatDifferentApi(info!.apiVersion),
      _ => null,
    };
    if (compat != null) {
      lines.add(
        check.usable
            ? ShadAlert(description: Text(compat))
            : ShadAlert.destructive(description: Text(compat)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < lines.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          lines[i],
        ],
      ],
    );
  }
}
