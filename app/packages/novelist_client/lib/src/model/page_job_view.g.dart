// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_job_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageJobView extends PageJobView {
  @override
  final BuiltList<JobView> items;
  @override
  final String? nextCursor;

  factory _$PageJobView([void Function(PageJobViewBuilder)? updates]) =>
      (PageJobViewBuilder()..update(updates))._build();

  _$PageJobView._({required this.items, this.nextCursor}) : super._();
  @override
  PageJobView rebuild(void Function(PageJobViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageJobViewBuilder toBuilder() => PageJobViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageJobView &&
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
    return (newBuiltValueToStringHelper(r'PageJobView')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageJobViewBuilder implements Builder<PageJobView, PageJobViewBuilder> {
  _$PageJobView? _$v;

  ListBuilder<JobView>? _items;
  ListBuilder<JobView> get items => _$this._items ??= ListBuilder<JobView>();
  set items(ListBuilder<JobView>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageJobViewBuilder() {
    PageJobView._defaults(this);
  }

  PageJobViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageJobView other) {
    _$v = other as _$PageJobView;
  }

  @override
  void update(void Function(PageJobViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageJobView build() => _build();

  _$PageJobView _build() {
    _$PageJobView _$result;
    try {
      _$result = _$v ??
          _$PageJobView._(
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
            r'PageJobView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
