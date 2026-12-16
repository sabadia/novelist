// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_token_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageTokenView extends PageTokenView {
  @override
  final BuiltList<TokenView> items;
  @override
  final String? nextCursor;

  factory _$PageTokenView([void Function(PageTokenViewBuilder)? updates]) =>
      (PageTokenViewBuilder()..update(updates))._build();

  _$PageTokenView._({required this.items, this.nextCursor}) : super._();
  @override
  PageTokenView rebuild(void Function(PageTokenViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageTokenViewBuilder toBuilder() => PageTokenViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageTokenView &&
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
    return (newBuiltValueToStringHelper(r'PageTokenView')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageTokenViewBuilder
    implements Builder<PageTokenView, PageTokenViewBuilder> {
  _$PageTokenView? _$v;

  ListBuilder<TokenView>? _items;
  ListBuilder<TokenView> get items =>
      _$this._items ??= ListBuilder<TokenView>();
  set items(ListBuilder<TokenView>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageTokenViewBuilder() {
    PageTokenView._defaults(this);
  }

  PageTokenViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageTokenView other) {
    _$v = other as _$PageTokenView;
  }

  @override
  void update(void Function(PageTokenViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageTokenView build() => _build();

  _$PageTokenView _build() {
    _$PageTokenView _$result;
    try {
      _$result = _$v ??
          _$PageTokenView._(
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
            r'PageTokenView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
