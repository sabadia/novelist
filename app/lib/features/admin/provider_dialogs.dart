import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novelist_app/core/app_error.dart';
import 'package:novelist_app/features/admin/providers_repository.dart';
import 'package:novelist_app/features/jobs/start_widgets.dart';
import 'package:novelist_app/l10n/l10n.dart';
import 'package:novelist_client/novelist_client.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

String kindName(AppLocalizations l10n, ProviderKind kind) {
  if (kind == ProviderKind.anthropic) return l10n.kindAnthropic;
  if (kind == ProviderKind.gemini) return l10n.kindGemini;
  if (kind == ProviderKind.ollama) return l10n.kindOllama;
  return l10n.kindOpenai;
}

/// What the server accepts as a connection's address: https, or http to this
/// computer, no credentials, query or fragment. Empty is "none".
bool validBaseUrl(String text) {
  final url = Uri.tryParse(text);
  if (url == null || !url.hasAuthority || url.host.isEmpty) return false;
  if (url.userInfo.isNotEmpty || url.hasQuery || url.hasFragment) return false;
  if (text.length > 2048 || text.contains(RegExp(r'[\s\u0000-\u001f\u007f]'))) {
    return false;
  }
  if (url.scheme == 'https') return true;
  return url.scheme == 'http' &&
      const {'localhost', '127.0.0.1', '[::1]', '::1'}.contains(url.host);
}

/// Whether a connection of this kind needs an address of its own.
bool needsAddress(ProviderKind kind) => kind == ProviderKind.openaiCompatible;

/// Makes a connection, or edits the name and address of [existing].
Future<void> showProviderForm(
  BuildContext context, {
  ProviderView? existing,
  required bool canStoreKey,
}) => showShadDialog<void>(
  context: context,
  builder: (_) => _ProviderForm(existing: existing, canStoreKey: canStoreKey),
);

class _ProviderForm extends ConsumerStatefulWidget {
  const _ProviderForm({required this.existing, required this.canStoreKey});

  final ProviderView? existing;
  final bool canStoreKey;

  @override
  ConsumerState<_ProviderForm> createState() => _ProviderFormState();
}

class _ProviderFormState extends ConsumerState<_ProviderForm> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _url = TextEditingController(text: widget.existing?.baseUrl);
  final _key = TextEditingController();
  late ProviderKind _kind =
      widget.existing?.provider ?? ProviderKind.openaiCompatible;
  bool _tried = false;
  bool _busy = false;
  AppError? _error;

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    _key.dispose();
    super.dispose();
  }

  String get _address => _url.text.trim();

  bool get _nameOk =>
      _name.text.trim().isNotEmpty && _name.text.trim().length <= 80;

  bool get _urlOk =>
      _address.isEmpty ? !needsAddress(_kind) : validBaseUrl(_address);

  Future<void> _save() async {
    setState(() {
      _tried = true;
      _error = null;
    });
    if (!_nameOk || !_urlOk) return;
    setState(() => _busy = true);
    final repo = ref.read(providersRepositoryProvider)!;
    try {
      final existing = widget.existing;
      if (existing == null) {
        await repo.create(
          name: _name.text.trim(),
          kind: _kind,
          baseUrl: _address.isEmpty ? null : _address,
          apiKey: _key.text.isEmpty ? null : _key.text,
        );
      } else {
        await repo.update(
          existing,
          name: _name.text.trim(),
          baseUrl: _address.isEmpty ? null : _address,
        );
      }
      ref.invalidate(providersProvider);
      ref.invalidate(secretStoreProvider);
      if (mounted) Navigator.of(context).pop();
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
    final creating = widget.existing == null;
    return ShadDialog(
      title: Text(creating ? l10n.providerNew : l10n.providerEdit),
      constraints: const BoxConstraints(maxWidth: 520),
      scrollable: true,
      actions: [
        ShadButton.ghost(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ShadButton(
          onPressed: _busy ? null : _save,
          child: Text(l10n.providerSave),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.providerName, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadInput(controller: _name, onChanged: (_) => setState(() {})),
          if (_tried && !_nameOk) ProblemLine(l10n.tokenNameRequired),
          if (creating) ...[
            const SizedBox(height: 12),
            Text(l10n.providerKind, style: theme.textTheme.small),
            const SizedBox(height: 4),
            ShadSelect<ProviderKind>(
              key: const ValueKey('provider-kind'),
              minWidth: 240,
              initialValue: _kind,
              onChanged: (v) => setState(() => _kind = v ?? _kind),
              selectedOptionBuilder: (context, v) => Text(kindName(l10n, v)),
              options: [
                for (final kind in ProviderKind.values)
                  ShadOption(value: kind, child: Text(kindName(l10n, kind))),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Text(l10n.providerUrl, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadInput(
            controller: _url,
            placeholder: Text(l10n.providerUrlHint),
            keyboardType: TextInputType.url,
            onChanged: (_) => setState(() {}),
          ),
          if (_tried && !_urlOk)
            ProblemLine(
              _address.isEmpty
                  ? l10n.providerUrlNeeded
                  : l10n.providerUrlInvalid,
            ),
          if (creating && widget.canStoreKey) ...[
            const SizedBox(height: 12),
            Text(l10n.providerKey, style: theme.textTheme.small),
            const SizedBox(height: 4),
            ShadInput(controller: _key, obscureText: true),
            const SizedBox(height: 4),
            Text(l10n.providerKeyHint, style: theme.textTheme.muted),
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

/// Asks for a key to store or replace; it is sent and never shown again.
Future<void> showKeyForm(BuildContext context, ProviderView provider) =>
    showShadDialog<void>(
      context: context,
      builder: (_) => _KeyForm(provider: provider),
    );

class _KeyForm extends ConsumerStatefulWidget {
  const _KeyForm({required this.provider});

  final ProviderView provider;

  @override
  ConsumerState<_KeyForm> createState() => _KeyFormState();
}

class _KeyFormState extends ConsumerState<_KeyForm> {
  final _key = TextEditingController();
  bool _busy = false;
  AppError? _error;

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_key.text.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(providersRepositoryProvider)!
          .setKey(widget.provider.id, _key.text);
      ref.invalidate(providersProvider);
      ref.invalidate(secretStoreProvider);
      if (mounted) Navigator.of(context).pop();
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
    return ShadDialog(
      title: Text(
        '${widget.provider.hasKey ? l10n.providerReplaceKey : l10n.providerSetKey}: '
        '${widget.provider.name}',
      ),
      constraints: const BoxConstraints(maxWidth: 520),
      actions: [
        ShadButton.ghost(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ShadButton(
          onPressed: _busy ? null : _save,
          child: Text(l10n.providerSave),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.providerKey, style: theme.textTheme.small),
          const SizedBox(height: 4),
          ShadInput(
            controller: _key,
            obscureText: true,
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 4),
          Text(l10n.providerKeyHint, style: theme.textTheme.muted),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShadAlert.destructive(description: Text(errorText(l10n, _error!))),
          ],
        ],
      ),
    );
  }
}
