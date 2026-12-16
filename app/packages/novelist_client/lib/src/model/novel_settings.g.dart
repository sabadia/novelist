// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'novel_settings.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$NovelSettings extends NovelSettings {
  @override
  final BuiltMap<String, Tier>? roleTiers;
  @override
  final String? usdBudget;

  factory _$NovelSettings([void Function(NovelSettingsBuilder)? updates]) =>
      (NovelSettingsBuilder()..update(updates))._build();

  _$NovelSettings._({this.roleTiers, this.usdBudget}) : super._();
  @override
  NovelSettings rebuild(void Function(NovelSettingsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NovelSettingsBuilder toBuilder() => NovelSettingsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NovelSettings &&
        roleTiers == other.roleTiers &&
        usdBudget == other.usdBudget;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, roleTiers.hashCode);
    _$hash = $jc(_$hash, usdBudget.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NovelSettings')
          ..add('roleTiers', roleTiers)
          ..add('usdBudget', usdBudget))
        .toString();
  }
}

class NovelSettingsBuilder
    implements Builder<NovelSettings, NovelSettingsBuilder> {
  _$NovelSettings? _$v;

  MapBuilder<String, Tier>? _roleTiers;
  MapBuilder<String, Tier> get roleTiers =>
      _$this._roleTiers ??= MapBuilder<String, Tier>();
  set roleTiers(MapBuilder<String, Tier>? roleTiers) =>
      _$this._roleTiers = roleTiers;

  String? _usdBudget;
  String? get usdBudget => _$this._usdBudget;
  set usdBudget(String? usdBudget) => _$this._usdBudget = usdBudget;

  NovelSettingsBuilder() {
    NovelSettings._defaults(this);
  }

  NovelSettingsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _roleTiers = $v.roleTiers?.toBuilder();
      _usdBudget = $v.usdBudget;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NovelSettings other) {
    _$v = other as _$NovelSettings;
  }

  @override
  void update(void Function(NovelSettingsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NovelSettings build() => _build();

  _$NovelSettings _build() {
    _$NovelSettings _$result;
    try {
      _$result = _$v ??
          _$NovelSettings._(
            roleTiers: _roleTiers?.build(),
            usdBudget: usdBudget,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'roleTiers';
        _roleTiers?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'NovelSettings', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
