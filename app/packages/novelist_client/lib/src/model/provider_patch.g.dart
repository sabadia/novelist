// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_patch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProviderPatch extends ProviderPatch {
  @override
  final String? baseUrl;
  @override
  final String? name;

  factory _$ProviderPatch([void Function(ProviderPatchBuilder)? updates]) =>
      (ProviderPatchBuilder()..update(updates))._build();

  _$ProviderPatch._({this.baseUrl, this.name}) : super._();
  @override
  ProviderPatch rebuild(void Function(ProviderPatchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProviderPatchBuilder toBuilder() => ProviderPatchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProviderPatch &&
        baseUrl == other.baseUrl &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, baseUrl.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProviderPatch')
          ..add('baseUrl', baseUrl)
          ..add('name', name))
        .toString();
  }
}

class ProviderPatchBuilder
    implements Builder<ProviderPatch, ProviderPatchBuilder> {
  _$ProviderPatch? _$v;

  String? _baseUrl;
  String? get baseUrl => _$this._baseUrl;
  set baseUrl(String? baseUrl) => _$this._baseUrl = baseUrl;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  ProviderPatchBuilder() {
    ProviderPatch._defaults(this);
  }

  ProviderPatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _baseUrl = $v.baseUrl;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProviderPatch other) {
    _$v = other as _$ProviderPatch;
  }

  @override
  void update(void Function(ProviderPatchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProviderPatch build() => _build();

  _$ProviderPatch _build() {
    final _$result = _$v ??
        _$ProviderPatch._(
          baseUrl: baseUrl,
          name: name,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
