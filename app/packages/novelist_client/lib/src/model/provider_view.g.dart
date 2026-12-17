// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProviderView extends ProviderView {
  @override
  final String? baseUrl;
  @override
  final DateTime? createdAt;
  @override
  final bool hasKey;
  @override
  final String id;
  @override
  final String? keyLast4;
  @override
  final bool? keyReadable;
  @override
  final String name;
  @override
  final ProviderKind provider;
  @override
  final DateTime? updatedAt;
  @override
  final int version;

  factory _$ProviderView([void Function(ProviderViewBuilder)? updates]) =>
      (ProviderViewBuilder()..update(updates))._build();

  _$ProviderView._(
      {this.baseUrl,
      this.createdAt,
      required this.hasKey,
      required this.id,
      this.keyLast4,
      this.keyReadable,
      required this.name,
      required this.provider,
      this.updatedAt,
      required this.version})
      : super._();
  @override
  ProviderView rebuild(void Function(ProviderViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProviderViewBuilder toBuilder() => ProviderViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProviderView &&
        baseUrl == other.baseUrl &&
        createdAt == other.createdAt &&
        hasKey == other.hasKey &&
        id == other.id &&
        keyLast4 == other.keyLast4 &&
        keyReadable == other.keyReadable &&
        name == other.name &&
        provider == other.provider &&
        updatedAt == other.updatedAt &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, baseUrl.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, hasKey.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, keyLast4.hashCode);
    _$hash = $jc(_$hash, keyReadable.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, provider.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProviderView')
          ..add('baseUrl', baseUrl)
          ..add('createdAt', createdAt)
          ..add('hasKey', hasKey)
          ..add('id', id)
          ..add('keyLast4', keyLast4)
          ..add('keyReadable', keyReadable)
          ..add('name', name)
          ..add('provider', provider)
          ..add('updatedAt', updatedAt)
          ..add('version', version))
        .toString();
  }
}

class ProviderViewBuilder
    implements Builder<ProviderView, ProviderViewBuilder> {
  _$ProviderView? _$v;

  String? _baseUrl;
  String? get baseUrl => _$this._baseUrl;
  set baseUrl(String? baseUrl) => _$this._baseUrl = baseUrl;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  bool? _hasKey;
  bool? get hasKey => _$this._hasKey;
  set hasKey(bool? hasKey) => _$this._hasKey = hasKey;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _keyLast4;
  String? get keyLast4 => _$this._keyLast4;
  set keyLast4(String? keyLast4) => _$this._keyLast4 = keyLast4;

  bool? _keyReadable;
  bool? get keyReadable => _$this._keyReadable;
  set keyReadable(bool? keyReadable) => _$this._keyReadable = keyReadable;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  ProviderKind? _provider;
  ProviderKind? get provider => _$this._provider;
  set provider(ProviderKind? provider) => _$this._provider = provider;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  ProviderViewBuilder() {
    ProviderView._defaults(this);
  }

  ProviderViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _baseUrl = $v.baseUrl;
      _createdAt = $v.createdAt;
      _hasKey = $v.hasKey;
      _id = $v.id;
      _keyLast4 = $v.keyLast4;
      _keyReadable = $v.keyReadable;
      _name = $v.name;
      _provider = $v.provider;
      _updatedAt = $v.updatedAt;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProviderView other) {
    _$v = other as _$ProviderView;
  }

  @override
  void update(void Function(ProviderViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProviderView build() => _build();

  _$ProviderView _build() {
    final _$result = _$v ??
        _$ProviderView._(
          baseUrl: baseUrl,
          createdAt: createdAt,
          hasKey: BuiltValueNullFieldError.checkNotNull(
              hasKey, r'ProviderView', 'hasKey'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'ProviderView', 'id'),
          keyLast4: keyLast4,
          keyReadable: keyReadable,
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'ProviderView', 'name'),
          provider: BuiltValueNullFieldError.checkNotNull(
              provider, r'ProviderView', 'provider'),
          updatedAt: updatedAt,
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'ProviderView', 'version'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
