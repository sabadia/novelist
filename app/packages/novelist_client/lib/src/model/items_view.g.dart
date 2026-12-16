// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ItemsView extends ItemsView {
  @override
  final BuiltList<String> items;
  @override
  final int version;

  factory _$ItemsView([void Function(ItemsViewBuilder)? updates]) =>
      (ItemsViewBuilder()..update(updates))._build();

  _$ItemsView._({required this.items, required this.version}) : super._();
  @override
  ItemsView rebuild(void Function(ItemsViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemsViewBuilder toBuilder() => ItemsViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemsView &&
        items == other.items &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ItemsView')
          ..add('items', items)
          ..add('version', version))
        .toString();
  }
}

class ItemsViewBuilder implements Builder<ItemsView, ItemsViewBuilder> {
  _$ItemsView? _$v;

  ListBuilder<String>? _items;
  ListBuilder<String> get items => _$this._items ??= ListBuilder<String>();
  set items(ListBuilder<String>? items) => _$this._items = items;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  ItemsViewBuilder() {
    ItemsView._defaults(this);
  }

  ItemsViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ItemsView other) {
    _$v = other as _$ItemsView;
  }

  @override
  void update(void Function(ItemsViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemsView build() => _build();

  _$ItemsView _build() {
    _$ItemsView _$result;
    try {
      _$result = _$v ??
          _$ItemsView._(
            items: items.build(),
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'ItemsView', 'version'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ItemsView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
