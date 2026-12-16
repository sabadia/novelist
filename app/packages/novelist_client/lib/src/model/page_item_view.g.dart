// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_item_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageItemView extends PageItemView {
  @override
  final BuiltList<ItemView> items;
  @override
  final String? nextCursor;

  factory _$PageItemView([void Function(PageItemViewBuilder)? updates]) =>
      (PageItemViewBuilder()..update(updates))._build();

  _$PageItemView._({required this.items, this.nextCursor}) : super._();
  @override
  PageItemView rebuild(void Function(PageItemViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageItemViewBuilder toBuilder() => PageItemViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageItemView &&
        items == other.items &&
        nextCursor == other.nextCursor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, nextCursor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PageItemView')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageItemViewBuilder
    implements Builder<PageItemView, PageItemViewBuilder> {
  _$PageItemView? _$v;

  ListBuilder<ItemView>? _items;
  ListBuilder<ItemView> get items => _$this._items ??= ListBuilder<ItemView>();
  set items(ListBuilder<ItemView>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageItemViewBuilder() {
    PageItemView._defaults(this);
  }

  PageItemViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageItemView other) {
    _$v = other as _$PageItemView;
  }

  @override
  void update(void Function(PageItemViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageItemView build() => _build();

  _$PageItemView _build() {
    _$PageItemView _$result;
    try {
      _$result = _$v ??
          _$PageItemView._(
            items: items.build(),
            nextCursor: nextCursor,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PageItemView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
