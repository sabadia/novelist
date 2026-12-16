// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_compatibility.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AppCompatibility extends AppCompatibility {
  @override
  final String? maxVersion;
  @override
  final String minVersion;

  factory _$AppCompatibility(
          [void Function(AppCompatibilityBuilder)? updates]) =>
      (AppCompatibilityBuilder()..update(updates))._build();

  _$AppCompatibility._({this.maxVersion, required this.minVersion}) : super._();
  @override
  AppCompatibility rebuild(void Function(AppCompatibilityBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AppCompatibilityBuilder toBuilder() =>
      AppCompatibilityBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AppCompatibility &&
        maxVersion == other.maxVersion &&
        minVersion == other.minVersion;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, maxVersion.hashCode);
    _$hash = $jc(_$hash, minVersion.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AppCompatibility')
          ..add('maxVersion', maxVersion)
          ..add('minVersion', minVersion))
        .toString();
  }
}

class AppCompatibilityBuilder
    implements Builder<AppCompatibility, AppCompatibilityBuilder> {
  _$AppCompatibility? _$v;

  String? _maxVersion;
  String? get maxVersion => _$this._maxVersion;
  set maxVersion(String? maxVersion) => _$this._maxVersion = maxVersion;

  String? _minVersion;
  String? get minVersion => _$this._minVersion;
  set minVersion(String? minVersion) => _$this._minVersion = minVersion;

  AppCompatibilityBuilder() {
    AppCompatibility._defaults(this);
  }

  AppCompatibilityBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _maxVersion = $v.maxVersion;
      _minVersion = $v.minVersion;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AppCompatibility other) {
    _$v = other as _$AppCompatibility;
  }

  @override
  void update(void Function(AppCompatibilityBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AppCompatibility build() => _build();

  _$AppCompatibility _build() {
    final _$result = _$v ??
        _$AppCompatibility._(
          maxVersion: maxVersion,
          minVersion: BuiltValueNullFieldError.checkNotNull(
              minVersion, r'AppCompatibility', 'minVersion'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
