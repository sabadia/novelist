// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'role_usage_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RoleUsageView extends RoleUsageView {
  @override
  final int calls;
  @override
  final String inFlightUsd;
  @override
  final int inputTokens;
  @override
  final int outputTokens;
  @override
  final String role;
  @override
  final String settledUsd;
  @override
  final String unresolvedUsd;

  factory _$RoleUsageView([void Function(RoleUsageViewBuilder)? updates]) =>
      (RoleUsageViewBuilder()..update(updates))._build();

  _$RoleUsageView._(
      {required this.calls,
      required this.inFlightUsd,
      required this.inputTokens,
      required this.outputTokens,
      required this.role,
      required this.settledUsd,
      required this.unresolvedUsd})
      : super._();
  @override
  RoleUsageView rebuild(void Function(RoleUsageViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RoleUsageViewBuilder toBuilder() => RoleUsageViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RoleUsageView &&
        calls == other.calls &&
        inFlightUsd == other.inFlightUsd &&
        inputTokens == other.inputTokens &&
        outputTokens == other.outputTokens &&
        role == other.role &&
        settledUsd == other.settledUsd &&
        unresolvedUsd == other.unresolvedUsd;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, calls.hashCode);
    _$hash = $jc(_$hash, inFlightUsd.hashCode);
    _$hash = $jc(_$hash, inputTokens.hashCode);
    _$hash = $jc(_$hash, outputTokens.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, settledUsd.hashCode);
    _$hash = $jc(_$hash, unresolvedUsd.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RoleUsageView')
          ..add('calls', calls)
          ..add('inFlightUsd', inFlightUsd)
          ..add('inputTokens', inputTokens)
          ..add('outputTokens', outputTokens)
          ..add('role', role)
          ..add('settledUsd', settledUsd)
          ..add('unresolvedUsd', unresolvedUsd))
        .toString();
  }
}

class RoleUsageViewBuilder
    implements Builder<RoleUsageView, RoleUsageViewBuilder> {
  _$RoleUsageView? _$v;

  int? _calls;
  int? get calls => _$this._calls;
  set calls(int? calls) => _$this._calls = calls;

  String? _inFlightUsd;
  String? get inFlightUsd => _$this._inFlightUsd;
  set inFlightUsd(String? inFlightUsd) => _$this._inFlightUsd = inFlightUsd;

  int? _inputTokens;
  int? get inputTokens => _$this._inputTokens;
  set inputTokens(int? inputTokens) => _$this._inputTokens = inputTokens;

  int? _outputTokens;
  int? get outputTokens => _$this._outputTokens;
  set outputTokens(int? outputTokens) => _$this._outputTokens = outputTokens;

  String? _role;
  String? get role => _$this._role;
  set role(String? role) => _$this._role = role;

  String? _settledUsd;
  String? get settledUsd => _$this._settledUsd;
  set settledUsd(String? settledUsd) => _$this._settledUsd = settledUsd;

  String? _unresolvedUsd;
  String? get unresolvedUsd => _$this._unresolvedUsd;
  set unresolvedUsd(String? unresolvedUsd) =>
      _$this._unresolvedUsd = unresolvedUsd;

  RoleUsageViewBuilder() {
    RoleUsageView._defaults(this);
  }

  RoleUsageViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _calls = $v.calls;
      _inFlightUsd = $v.inFlightUsd;
      _inputTokens = $v.inputTokens;
      _outputTokens = $v.outputTokens;
      _role = $v.role;
      _settledUsd = $v.settledUsd;
      _unresolvedUsd = $v.unresolvedUsd;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RoleUsageView other) {
    _$v = other as _$RoleUsageView;
  }

  @override
  void update(void Function(RoleUsageViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RoleUsageView build() => _build();

  _$RoleUsageView _build() {
    final _$result = _$v ??
        _$RoleUsageView._(
          calls: BuiltValueNullFieldError.checkNotNull(
              calls, r'RoleUsageView', 'calls'),
          inFlightUsd: BuiltValueNullFieldError.checkNotNull(
              inFlightUsd, r'RoleUsageView', 'inFlightUsd'),
          inputTokens: BuiltValueNullFieldError.checkNotNull(
              inputTokens, r'RoleUsageView', 'inputTokens'),
          outputTokens: BuiltValueNullFieldError.checkNotNull(
              outputTokens, r'RoleUsageView', 'outputTokens'),
          role: BuiltValueNullFieldError.checkNotNull(
              role, r'RoleUsageView', 'role'),
          settledUsd: BuiltValueNullFieldError.checkNotNull(
              settledUsd, r'RoleUsageView', 'settledUsd'),
          unresolvedUsd: BuiltValueNullFieldError.checkNotNull(
              unresolvedUsd, r'RoleUsageView', 'unresolvedUsd'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
