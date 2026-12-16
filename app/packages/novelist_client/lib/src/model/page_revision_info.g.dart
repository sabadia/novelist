// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_revision_info.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageRevisionInfo extends PageRevisionInfo {
  @override
  final BuiltList<RevisionInfo> items;
  @override
  final String? nextCursor;

  factory _$PageRevisionInfo(
          [void Function(PageRevisionInfoBuilder)? updates]) =>
      (PageRevisionInfoBuilder()..update(updates))._build();

  _$PageRevisionInfo._({required this.items, this.nextCursor}) : super._();
  @override
  PageRevisionInfo rebuild(void Function(PageRevisionInfoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageRevisionInfoBuilder toBuilder() =>
      PageRevisionInfoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageRevisionInfo &&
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
    return (newBuiltValueToStringHelper(r'PageRevisionInfo')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageRevisionInfoBuilder
    implements Builder<PageRevisionInfo, PageRevisionInfoBuilder> {
  _$PageRevisionInfo? _$v;

  ListBuilder<RevisionInfo>? _items;
  ListBuilder<RevisionInfo> get items =>
      _$this._items ??= ListBuilder<RevisionInfo>();
  set items(ListBuilder<RevisionInfo>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageRevisionInfoBuilder() {
    PageRevisionInfo._defaults(this);
  }

  PageRevisionInfoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageRevisionInfo other) {
    _$v = other as _$PageRevisionInfo;
  }

  @override
  void update(void Function(PageRevisionInfoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageRevisionInfo build() => _build();

  _$PageRevisionInfo _build() {
    _$PageRevisionInfo _$result;
    try {
      _$result = _$v ??
          _$PageRevisionInfo._(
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
            r'PageRevisionInfo', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
