// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_export_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageExportView extends PageExportView {
  @override
  final BuiltList<ExportView> items;
  @override
  final String? nextCursor;

  factory _$PageExportView([void Function(PageExportViewBuilder)? updates]) =>
      (PageExportViewBuilder()..update(updates))._build();

  _$PageExportView._({required this.items, this.nextCursor}) : super._();
  @override
  PageExportView rebuild(void Function(PageExportViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageExportViewBuilder toBuilder() => PageExportViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageExportView &&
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
    return (newBuiltValueToStringHelper(r'PageExportView')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageExportViewBuilder
    implements Builder<PageExportView, PageExportViewBuilder> {
  _$PageExportView? _$v;

  ListBuilder<ExportView>? _items;
  ListBuilder<ExportView> get items =>
      _$this._items ??= ListBuilder<ExportView>();
  set items(ListBuilder<ExportView>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageExportViewBuilder() {
    PageExportView._defaults(this);
  }

  PageExportViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageExportView other) {
    _$v = other as _$PageExportView;
  }

  @override
  void update(void Function(PageExportViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageExportView build() => _build();

  _$PageExportView _build() {
    _$PageExportView _$result;
    try {
      _$result = _$v ??
          _$PageExportView._(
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
            r'PageExportView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
