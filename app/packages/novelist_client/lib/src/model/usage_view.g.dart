// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'usage_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UsageView extends UsageView {
  @override
  final String? budgetUsd;
  @override
  final String inFlightUsd;
  @override
  final String? remainingUsd;
  @override
  final BuiltList<RoleUsageView> roles;
  @override
  final String settledUsd;
  @override
  final String totalUsd;
  @override
  final String unresolvedUsd;
  @override
  final String? usdPerThousandWords;
  @override
  final int? words;

  factory _$UsageView([void Function(UsageViewBuilder)? updates]) =>
      (UsageViewBuilder()..update(updates))._build();

  _$UsageView._(
      {this.budgetUsd,
      required this.inFlightUsd,
      this.remainingUsd,
      required this.roles,
      required this.settledUsd,
      required this.totalUsd,
      required this.unresolvedUsd,
      this.usdPerThousandWords,
      this.words})
      : super._();
  @override
  UsageView rebuild(void Function(UsageViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UsageViewBuilder toBuilder() => UsageViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UsageView &&
        budgetUsd == other.budgetUsd &&
        inFlightUsd == other.inFlightUsd &&
        remainingUsd == other.remainingUsd &&
        roles == other.roles &&
        settledUsd == other.settledUsd &&
        totalUsd == other.totalUsd &&
        unresolvedUsd == other.unresolvedUsd &&
        usdPerThousandWords == other.usdPerThousandWords &&
        words == other.words;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, budgetUsd.hashCode);
    _$hash = $jc(_$hash, inFlightUsd.hashCode);
    _$hash = $jc(_$hash, remainingUsd.hashCode);
    _$hash = $jc(_$hash, roles.hashCode);
    _$hash = $jc(_$hash, settledUsd.hashCode);
    _$hash = $jc(_$hash, totalUsd.hashCode);
    _$hash = $jc(_$hash, unresolvedUsd.hashCode);
    _$hash = $jc(_$hash, usdPerThousandWords.hashCode);
    _$hash = $jc(_$hash, words.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UsageView')
          ..add('budgetUsd', budgetUsd)
          ..add('inFlightUsd', inFlightUsd)
          ..add('remainingUsd', remainingUsd)
          ..add('roles', roles)
          ..add('settledUsd', settledUsd)
          ..add('totalUsd', totalUsd)
          ..add('unresolvedUsd', unresolvedUsd)
          ..add('usdPerThousandWords', usdPerThousandWords)
          ..add('words', words))
        .toString();
  }
}

class UsageViewBuilder implements Builder<UsageView, UsageViewBuilder> {
  _$UsageView? _$v;

  String? _budgetUsd;
  String? get budgetUsd => _$this._budgetUsd;
  set budgetUsd(String? budgetUsd) => _$this._budgetUsd = budgetUsd;

  String? _inFlightUsd;
  String? get inFlightUsd => _$this._inFlightUsd;
  set inFlightUsd(String? inFlightUsd) => _$this._inFlightUsd = inFlightUsd;

  String? _remainingUsd;
  String? get remainingUsd => _$this._remainingUsd;
  set remainingUsd(String? remainingUsd) => _$this._remainingUsd = remainingUsd;

  ListBuilder<RoleUsageView>? _roles;
  ListBuilder<RoleUsageView> get roles =>
      _$this._roles ??= ListBuilder<RoleUsageView>();
  set roles(ListBuilder<RoleUsageView>? roles) => _$this._roles = roles;

  String? _settledUsd;
  String? get settledUsd => _$this._settledUsd;
  set settledUsd(String? settledUsd) => _$this._settledUsd = settledUsd;

  String? _totalUsd;
  String? get totalUsd => _$this._totalUsd;
  set totalUsd(String? totalUsd) => _$this._totalUsd = totalUsd;

  String? _unresolvedUsd;
  String? get unresolvedUsd => _$this._unresolvedUsd;
  set unresolvedUsd(String? unresolvedUsd) =>
      _$this._unresolvedUsd = unresolvedUsd;

  String? _usdPerThousandWords;
  String? get usdPerThousandWords => _$this._usdPerThousandWords;
  set usdPerThousandWords(String? usdPerThousandWords) =>
      _$this._usdPerThousandWords = usdPerThousandWords;

  int? _words;
  int? get words => _$this._words;
  set words(int? words) => _$this._words = words;

  UsageViewBuilder() {
    UsageView._defaults(this);
  }

  UsageViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _budgetUsd = $v.budgetUsd;
      _inFlightUsd = $v.inFlightUsd;
      _remainingUsd = $v.remainingUsd;
      _roles = $v.roles.toBuilder();
      _settledUsd = $v.settledUsd;
      _totalUsd = $v.totalUsd;
      _unresolvedUsd = $v.unresolvedUsd;
      _usdPerThousandWords = $v.usdPerThousandWords;
      _words = $v.words;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UsageView other) {
    _$v = other as _$UsageView;
  }

  @override
  void update(void Function(UsageViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UsageView build() => _build();

  _$UsageView _build() {
    _$UsageView _$result;
    try {
      _$result = _$v ??
          _$UsageView._(
            budgetUsd: budgetUsd,
            inFlightUsd: BuiltValueNullFieldError.checkNotNull(
                inFlightUsd, r'UsageView', 'inFlightUsd'),
            remainingUsd: remainingUsd,
            roles: roles.build(),
            settledUsd: BuiltValueNullFieldError.checkNotNull(
                settledUsd, r'UsageView', 'settledUsd'),
            totalUsd: BuiltValueNullFieldError.checkNotNull(
                totalUsd, r'UsageView', 'totalUsd'),
            unresolvedUsd: BuiltValueNullFieldError.checkNotNull(
                unresolvedUsd, r'UsageView', 'unresolvedUsd'),
            usdPerThousandWords: usdPerThousandWords,
            words: words,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'roles';
        roles.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'UsageView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
