// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'system_settings.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SystemSettings extends SystemSettings {
  @override
  final int? authFailuresPerMinute;
  @override
  final int? rateLimitPerMinute;

  factory _$SystemSettings([void Function(SystemSettingsBuilder)? updates]) =>
      (SystemSettingsBuilder()..update(updates))._build();

  _$SystemSettings._({this.authFailuresPerMinute, this.rateLimitPerMinute})
      : super._();
  @override
  SystemSettings rebuild(void Function(SystemSettingsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SystemSettingsBuilder toBuilder() => SystemSettingsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SystemSettings &&
        authFailuresPerMinute == other.authFailuresPerMinute &&
        rateLimitPerMinute == other.rateLimitPerMinute;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, authFailuresPerMinute.hashCode);
    _$hash = $jc(_$hash, rateLimitPerMinute.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SystemSettings')
          ..add('authFailuresPerMinute', authFailuresPerMinute)
          ..add('rateLimitPerMinute', rateLimitPerMinute))
        .toString();
  }
}

class SystemSettingsBuilder
    implements Builder<SystemSettings, SystemSettingsBuilder> {
  _$SystemSettings? _$v;

  int? _authFailuresPerMinute;
  int? get authFailuresPerMinute => _$this._authFailuresPerMinute;
  set authFailuresPerMinute(int? authFailuresPerMinute) =>
      _$this._authFailuresPerMinute = authFailuresPerMinute;

  int? _rateLimitPerMinute;
  int? get rateLimitPerMinute => _$this._rateLimitPerMinute;
  set rateLimitPerMinute(int? rateLimitPerMinute) =>
      _$this._rateLimitPerMinute = rateLimitPerMinute;

  SystemSettingsBuilder() {
    SystemSettings._defaults(this);
  }

  SystemSettingsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _authFailuresPerMinute = $v.authFailuresPerMinute;
      _rateLimitPerMinute = $v.rateLimitPerMinute;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SystemSettings other) {
    _$v = other as _$SystemSettings;
  }

  @override
  void update(void Function(SystemSettingsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SystemSettings build() => _build();

  _$SystemSettings _build() {
    final _$result = _$v ??
        _$SystemSettings._(
          authFailuresPerMinute: authFailuresPerMinute,
          rateLimitPerMinute: rateLimitPerMinute,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
