// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SettingsView extends SettingsView {
  @override
  final BuiltList<Tier>? configuredTiers;
  @override
  final BuiltMap<String, Tier> defaults;
  @override
  final BuiltMap<String, Tier>? roleTiers;
  @override
  final String? usdBudget;
  @override
  final int version;

  factory _$SettingsView([void Function(SettingsViewBuilder)? updates]) =>
      (SettingsViewBuilder()..update(updates))._build();

  _$SettingsView._(
      {this.configuredTiers,
      required this.defaults,
      this.roleTiers,
      this.usdBudget,
      required this.version})
      : super._();
  @override
  SettingsView rebuild(void Function(SettingsViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SettingsViewBuilder toBuilder() => SettingsViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SettingsView &&
        configuredTiers == other.configuredTiers &&
        defaults == other.defaults &&
        roleTiers == other.roleTiers &&
        usdBudget == other.usdBudget &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, configuredTiers.hashCode);
    _$hash = $jc(_$hash, defaults.hashCode);
    _$hash = $jc(_$hash, roleTiers.hashCode);
    _$hash = $jc(_$hash, usdBudget.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SettingsView')
          ..add('configuredTiers', configuredTiers)
          ..add('defaults', defaults)
          ..add('roleTiers', roleTiers)
          ..add('usdBudget', usdBudget)
          ..add('version', version))
        .toString();
  }
}

class SettingsViewBuilder
    implements Builder<SettingsView, SettingsViewBuilder> {
  _$SettingsView? _$v;

  ListBuilder<Tier>? _configuredTiers;
  ListBuilder<Tier> get configuredTiers =>
      _$this._configuredTiers ??= ListBuilder<Tier>();
  set configuredTiers(ListBuilder<Tier>? configuredTiers) =>
      _$this._configuredTiers = configuredTiers;

  MapBuilder<String, Tier>? _defaults;
  MapBuilder<String, Tier> get defaults =>
      _$this._defaults ??= MapBuilder<String, Tier>();
  set defaults(MapBuilder<String, Tier>? defaults) =>
      _$this._defaults = defaults;

  MapBuilder<String, Tier>? _roleTiers;
  MapBuilder<String, Tier> get roleTiers =>
      _$this._roleTiers ??= MapBuilder<String, Tier>();
  set roleTiers(MapBuilder<String, Tier>? roleTiers) =>
      _$this._roleTiers = roleTiers;

  String? _usdBudget;
  String? get usdBudget => _$this._usdBudget;
  set usdBudget(String? usdBudget) => _$this._usdBudget = usdBudget;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  SettingsViewBuilder() {
    SettingsView._defaults(this);
  }

  SettingsViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _configuredTiers = $v.configuredTiers?.toBuilder();
      _defaults = $v.defaults.toBuilder();
      _roleTiers = $v.roleTiers?.toBuilder();
      _usdBudget = $v.usdBudget;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SettingsView other) {
    _$v = other as _$SettingsView;
  }

  @override
  void update(void Function(SettingsViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SettingsView build() => _build();

  _$SettingsView _build() {
    _$SettingsView _$result;
    try {
      _$result = _$v ??
          _$SettingsView._(
            configuredTiers: _configuredTiers?.build(),
            defaults: defaults.build(),
            roleTiers: _roleTiers?.build(),
            usdBudget: usdBudget,
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'SettingsView', 'version'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'configuredTiers';
        _configuredTiers?.build();
        _$failedField = 'defaults';
        defaults.build();
        _$failedField = 'roleTiers';
        _roleTiers?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SettingsView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
