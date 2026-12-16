// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_entity_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageEntityView extends PageEntityView {
  @override
  final BuiltList<EntityView> items;
  @override
  final String? nextCursor;

  factory _$PageEntityView([void Function(PageEntityViewBuilder)? updates]) =>
      (PageEntityViewBuilder()..update(updates))._build();

  _$PageEntityView._({required this.items, this.nextCursor}) : super._();
  @override
  PageEntityView rebuild(void Function(PageEntityViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageEntityViewBuilder toBuilder() => PageEntityViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageEntityView &&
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
    return (newBuiltValueToStringHelper(r'PageEntityView')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageEntityViewBuilder
    implements Builder<PageEntityView, PageEntityViewBuilder> {
  _$PageEntityView? _$v;

  ListBuilder<EntityView>? _items;
  ListBuilder<EntityView> get items =>
      _$this._items ??= ListBuilder<EntityView>();
  set items(ListBuilder<EntityView>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageEntityViewBuilder() {
    PageEntityView._defaults(this);
  }

  PageEntityViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageEntityView other) {
    _$v = other as _$PageEntityView;
  }

  @override
  void update(void Function(PageEntityViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageEntityView build() => _build();

  _$PageEntityView _build() {
    _$PageEntityView _$result;
    try {
      _$result = _$v ??
          _$PageEntityView._(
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
            r'PageEntityView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
