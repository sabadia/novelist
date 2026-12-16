// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_novel_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageNovelView extends PageNovelView {
  @override
  final BuiltList<NovelView> items;
  @override
  final String? nextCursor;

  factory _$PageNovelView([void Function(PageNovelViewBuilder)? updates]) =>
      (PageNovelViewBuilder()..update(updates))._build();

  _$PageNovelView._({required this.items, this.nextCursor}) : super._();
  @override
  PageNovelView rebuild(void Function(PageNovelViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageNovelViewBuilder toBuilder() => PageNovelViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageNovelView &&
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
    return (newBuiltValueToStringHelper(r'PageNovelView')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageNovelViewBuilder
    implements Builder<PageNovelView, PageNovelViewBuilder> {
  _$PageNovelView? _$v;

  ListBuilder<NovelView>? _items;
  ListBuilder<NovelView> get items =>
      _$this._items ??= ListBuilder<NovelView>();
  set items(ListBuilder<NovelView>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageNovelViewBuilder() {
    PageNovelView._defaults(this);
  }

  PageNovelViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageNovelView other) {
    _$v = other as _$PageNovelView;
  }

  @override
  void update(void Function(PageNovelViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageNovelView build() => _build();

  _$PageNovelView _build() {
    _$PageNovelView _$result;
    try {
      _$result = _$v ??
          _$PageNovelView._(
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
            r'PageNovelView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
