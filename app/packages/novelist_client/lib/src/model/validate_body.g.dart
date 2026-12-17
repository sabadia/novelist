// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'validate_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ValidateBody extends ValidateBody {
  @override
  final ModelsConfig? models;
  @override
  final SystemSettings? system;

  factory _$ValidateBody([void Function(ValidateBodyBuilder)? updates]) =>
      (ValidateBodyBuilder()..update(updates))._build();

  _$ValidateBody._({this.models, this.system}) : super._();
  @override
  ValidateBody rebuild(void Function(ValidateBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ValidateBodyBuilder toBuilder() => ValidateBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ValidateBody &&
        models == other.models &&
        system == other.system;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, models.hashCode);
    _$hash = $jc(_$hash, system.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ValidateBody')
          ..add('models', models)
          ..add('system', system))
        .toString();
  }
}

class ValidateBodyBuilder
    implements Builder<ValidateBody, ValidateBodyBuilder> {
  _$ValidateBody? _$v;

  ModelsConfigBuilder? _models;
  ModelsConfigBuilder get models => _$this._models ??= ModelsConfigBuilder();
  set models(ModelsConfigBuilder? models) => _$this._models = models;

  SystemSettingsBuilder? _system;
  SystemSettingsBuilder get system =>
      _$this._system ??= SystemSettingsBuilder();
  set system(SystemSettingsBuilder? system) => _$this._system = system;

  ValidateBodyBuilder() {
    ValidateBody._defaults(this);
  }

  ValidateBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _models = $v.models?.toBuilder();
      _system = $v.system?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ValidateBody other) {
    _$v = other as _$ValidateBody;
  }

  @override
  void update(void Function(ValidateBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ValidateBody build() => _build();

  _$ValidateBody _build() {
    _$ValidateBody _$result;
    try {
      _$result = _$v ??
          _$ValidateBody._(
            models: _models?.build(),
            system: _system?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'models';
        _models?.build();
        _$failedField = 'system';
        _system?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ValidateBody', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
