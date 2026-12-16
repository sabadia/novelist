// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_list.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BranchList extends BranchList {
  @override
  final BuiltList<BranchView> items;

  factory _$BranchList([void Function(BranchListBuilder)? updates]) =>
      (BranchListBuilder()..update(updates))._build();

  _$BranchList._({required this.items}) : super._();
  @override
  BranchList rebuild(void Function(BranchListBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BranchListBuilder toBuilder() => BranchListBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BranchList && items == other.items;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BranchList')..add('items', items))
        .toString();
  }
}

class BranchListBuilder implements Builder<BranchList, BranchListBuilder> {
  _$BranchList? _$v;

  ListBuilder<BranchView>? _items;
  ListBuilder<BranchView> get items =>
      _$this._items ??= ListBuilder<BranchView>();
  set items(ListBuilder<BranchView>? items) => _$this._items = items;

  BranchListBuilder() {
    BranchList._defaults(this);
  }

  BranchListBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BranchList other) {
    _$v = other as _$BranchList;
  }

  @override
  void update(void Function(BranchListBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BranchList build() => _build();

  _$BranchList _build() {
    _$BranchList _$result;
    try {
      _$result = _$v ??
          _$BranchList._(
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BranchList', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
