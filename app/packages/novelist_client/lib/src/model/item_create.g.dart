// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ItemCreate extends ItemCreate {
  @override
  final int? opensAt;
  @override
  final String text;

  factory _$ItemCreate([void Function(ItemCreateBuilder)? updates]) =>
      (ItemCreateBuilder()..update(updates))._build();

  _$ItemCreate._({this.opensAt, required this.text}) : super._();
  @override
  ItemCreate rebuild(void Function(ItemCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemCreateBuilder toBuilder() => ItemCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemCreate &&
        opensAt == other.opensAt &&
        text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, opensAt.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ItemCreate')
          ..add('opensAt', opensAt)
          ..add('text', text))
        .toString();
  }
}

class ItemCreateBuilder implements Builder<ItemCreate, ItemCreateBuilder> {
  _$ItemCreate? _$v;

  int? _opensAt;
  int? get opensAt => _$this._opensAt;
  set opensAt(int? opensAt) => _$this._opensAt = opensAt;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  ItemCreateBuilder() {
    ItemCreate._defaults(this);
  }

  ItemCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _opensAt = $v.opensAt;
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ItemCreate other) {
    _$v = other as _$ItemCreate;
  }

  @override
  void update(void Function(ItemCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemCreate build() => _build();

  _$ItemCreate _build() {
    final _$result = _$v ??
        _$ItemCreate._(
          opensAt: opensAt,
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'ItemCreate', 'text'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
