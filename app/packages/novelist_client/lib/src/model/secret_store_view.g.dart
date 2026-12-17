// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'secret_store_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SecretStoreView extends SecretStoreView {
  @override
  final bool configured;
  @override
  final int storedKeys;
  @override
  final int unreadableKeys;

  factory _$SecretStoreView([void Function(SecretStoreViewBuilder)? updates]) =>
      (SecretStoreViewBuilder()..update(updates))._build();

  _$SecretStoreView._(
      {required this.configured,
      required this.storedKeys,
      required this.unreadableKeys})
      : super._();
  @override
  SecretStoreView rebuild(void Function(SecretStoreViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SecretStoreViewBuilder toBuilder() => SecretStoreViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SecretStoreView &&
        configured == other.configured &&
        storedKeys == other.storedKeys &&
        unreadableKeys == other.unreadableKeys;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, configured.hashCode);
    _$hash = $jc(_$hash, storedKeys.hashCode);
    _$hash = $jc(_$hash, unreadableKeys.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SecretStoreView')
          ..add('configured', configured)
          ..add('storedKeys', storedKeys)
          ..add('unreadableKeys', unreadableKeys))
        .toString();
  }
}

class SecretStoreViewBuilder
    implements Builder<SecretStoreView, SecretStoreViewBuilder> {
  _$SecretStoreView? _$v;

  bool? _configured;
  bool? get configured => _$this._configured;
  set configured(bool? configured) => _$this._configured = configured;

  int? _storedKeys;
  int? get storedKeys => _$this._storedKeys;
  set storedKeys(int? storedKeys) => _$this._storedKeys = storedKeys;

  int? _unreadableKeys;
  int? get unreadableKeys => _$this._unreadableKeys;
  set unreadableKeys(int? unreadableKeys) =>
      _$this._unreadableKeys = unreadableKeys;

  SecretStoreViewBuilder() {
    SecretStoreView._defaults(this);
  }

  SecretStoreViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _configured = $v.configured;
      _storedKeys = $v.storedKeys;
      _unreadableKeys = $v.unreadableKeys;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SecretStoreView other) {
    _$v = other as _$SecretStoreView;
  }

  @override
  void update(void Function(SecretStoreViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SecretStoreView build() => _build();

  _$SecretStoreView _build() {
    final _$result = _$v ??
        _$SecretStoreView._(
          configured: BuiltValueNullFieldError.checkNotNull(
              configured, r'SecretStoreView', 'configured'),
          storedKeys: BuiltValueNullFieldError.checkNotNull(
              storedKeys, r'SecretStoreView', 'storedKeys'),
          unreadableKeys: BuiltValueNullFieldError.checkNotNull(
              unreadableKeys, r'SecretStoreView', 'unreadableKeys'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
