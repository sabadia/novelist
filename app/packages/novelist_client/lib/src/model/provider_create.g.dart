// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProviderCreate extends ProviderCreate {
  @override
  final String? apiKey;
  @override
  final String? baseUrl;
  @override
  final String name;
  @override
  final ProviderKind provider;

  factory _$ProviderCreate([void Function(ProviderCreateBuilder)? updates]) =>
      (ProviderCreateBuilder()..update(updates))._build();

  _$ProviderCreate._(
      {this.apiKey, this.baseUrl, required this.name, required this.provider})
      : super._();
  @override
  ProviderCreate rebuild(void Function(ProviderCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProviderCreateBuilder toBuilder() => ProviderCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProviderCreate &&
        apiKey == other.apiKey &&
        baseUrl == other.baseUrl &&
        name == other.name &&
        provider == other.provider;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, apiKey.hashCode);
    _$hash = $jc(_$hash, baseUrl.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, provider.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProviderCreate')
          ..add('apiKey', apiKey)
          ..add('baseUrl', baseUrl)
          ..add('name', name)
          ..add('provider', provider))
        .toString();
  }
}

class ProviderCreateBuilder
    implements Builder<ProviderCreate, ProviderCreateBuilder> {
  _$ProviderCreate? _$v;

  String? _apiKey;
  String? get apiKey => _$this._apiKey;
  set apiKey(String? apiKey) => _$this._apiKey = apiKey;

  String? _baseUrl;
  String? get baseUrl => _$this._baseUrl;
  set baseUrl(String? baseUrl) => _$this._baseUrl = baseUrl;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  ProviderKind? _provider;
  ProviderKind? get provider => _$this._provider;
  set provider(ProviderKind? provider) => _$this._provider = provider;

  ProviderCreateBuilder() {
    ProviderCreate._defaults(this);
  }

  ProviderCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _apiKey = $v.apiKey;
      _baseUrl = $v.baseUrl;
      _name = $v.name;
      _provider = $v.provider;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProviderCreate other) {
    _$v = other as _$ProviderCreate;
  }

  @override
  void update(void Function(ProviderCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProviderCreate build() => _build();

  _$ProviderCreate _build() {
    final _$result = _$v ??
        _$ProviderCreate._(
          apiKey: apiKey,
          baseUrl: baseUrl,
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'ProviderCreate', 'name'),
          provider: BuiltValueNullFieldError.checkNotNull(
              provider, r'ProviderCreate', 'provider'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
