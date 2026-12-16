// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assertion_page.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssertionPage extends AssertionPage {
  @override
  final BuiltList<AssertionView> items;
  @override
  final int? nextAfter;

  factory _$AssertionPage([void Function(AssertionPageBuilder)? updates]) =>
      (AssertionPageBuilder()..update(updates))._build();

  _$AssertionPage._({required this.items, this.nextAfter}) : super._();
  @override
  AssertionPage rebuild(void Function(AssertionPageBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssertionPageBuilder toBuilder() => AssertionPageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssertionPage &&
        items == other.items &&
        nextAfter == other.nextAfter;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, nextAfter.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssertionPage')
          ..add('items', items)
          ..add('nextAfter', nextAfter))
        .toString();
  }
}

class AssertionPageBuilder
    implements Builder<AssertionPage, AssertionPageBuilder> {
  _$AssertionPage? _$v;

  ListBuilder<AssertionView>? _items;
  ListBuilder<AssertionView> get items =>
      _$this._items ??= ListBuilder<AssertionView>();
  set items(ListBuilder<AssertionView>? items) => _$this._items = items;

  int? _nextAfter;
  int? get nextAfter => _$this._nextAfter;
  set nextAfter(int? nextAfter) => _$this._nextAfter = nextAfter;

  AssertionPageBuilder() {
    AssertionPage._defaults(this);
  }

  AssertionPageBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextAfter = $v.nextAfter;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssertionPage other) {
    _$v = other as _$AssertionPage;
  }

  @override
  void update(void Function(AssertionPageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssertionPage build() => _build();

  _$AssertionPage _build() {
    _$AssertionPage _$result;
    try {
      _$result = _$v ??
          _$AssertionPage._(
            items: items.build(),
            nextAfter: nextAfter,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AssertionPage', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
