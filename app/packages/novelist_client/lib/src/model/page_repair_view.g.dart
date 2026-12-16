// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_repair_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageRepairView extends PageRepairView {
  @override
  final BuiltList<RepairView> items;
  @override
  final String? nextCursor;

  factory _$PageRepairView([void Function(PageRepairViewBuilder)? updates]) =>
      (PageRepairViewBuilder()..update(updates))._build();

  _$PageRepairView._({required this.items, this.nextCursor}) : super._();
  @override
  PageRepairView rebuild(void Function(PageRepairViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageRepairViewBuilder toBuilder() => PageRepairViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageRepairView &&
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
    return (newBuiltValueToStringHelper(r'PageRepairView')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageRepairViewBuilder
    implements Builder<PageRepairView, PageRepairViewBuilder> {
  _$PageRepairView? _$v;

  ListBuilder<RepairView>? _items;
  ListBuilder<RepairView> get items =>
      _$this._items ??= ListBuilder<RepairView>();
  set items(ListBuilder<RepairView>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageRepairViewBuilder() {
    PageRepairView._defaults(this);
  }

  PageRepairViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageRepairView other) {
    _$v = other as _$PageRepairView;
  }

  @override
  void update(void Function(PageRepairViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageRepairView build() => _build();

  _$PageRepairView _build() {
    _$PageRepairView _$result;
    try {
      _$result = _$v ??
          _$PageRepairView._(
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
            r'PageRepairView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
