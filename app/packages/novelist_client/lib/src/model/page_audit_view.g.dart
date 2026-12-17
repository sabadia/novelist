// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_audit_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageAuditView extends PageAuditView {
  @override
  final BuiltList<AuditView> items;
  @override
  final String? nextCursor;

  factory _$PageAuditView([void Function(PageAuditViewBuilder)? updates]) =>
      (PageAuditViewBuilder()..update(updates))._build();

  _$PageAuditView._({required this.items, this.nextCursor}) : super._();
  @override
  PageAuditView rebuild(void Function(PageAuditViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageAuditViewBuilder toBuilder() => PageAuditViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageAuditView &&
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
    return (newBuiltValueToStringHelper(r'PageAuditView')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageAuditViewBuilder
    implements Builder<PageAuditView, PageAuditViewBuilder> {
  _$PageAuditView? _$v;

  ListBuilder<AuditView>? _items;
  ListBuilder<AuditView> get items =>
      _$this._items ??= ListBuilder<AuditView>();
  set items(ListBuilder<AuditView>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageAuditViewBuilder() {
    PageAuditView._defaults(this);
  }

  PageAuditViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageAuditView other) {
    _$v = other as _$PageAuditView;
  }

  @override
  void update(void Function(PageAuditViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageAuditView build() => _build();

  _$PageAuditView _build() {
    _$PageAuditView _$result;
    try {
      _$result = _$v ??
          _$PageAuditView._(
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
            r'PageAuditView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
