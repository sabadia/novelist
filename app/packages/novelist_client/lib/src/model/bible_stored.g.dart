// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bible_stored.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BibleStored extends BibleStored {
  @override
  final int facts;

  factory _$BibleStored([void Function(BibleStoredBuilder)? updates]) =>
      (BibleStoredBuilder()..update(updates))._build();

  _$BibleStored._({required this.facts}) : super._();
  @override
  BibleStored rebuild(void Function(BibleStoredBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BibleStoredBuilder toBuilder() => BibleStoredBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BibleStored && facts == other.facts;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, facts.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BibleStored')..add('facts', facts))
        .toString();
  }
}

class BibleStoredBuilder implements Builder<BibleStored, BibleStoredBuilder> {
  _$BibleStored? _$v;

  int? _facts;
  int? get facts => _$this._facts;
  set facts(int? facts) => _$this._facts = facts;

  BibleStoredBuilder() {
    BibleStored._defaults(this);
  }

  BibleStoredBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _facts = $v.facts;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BibleStored other) {
    _$v = other as _$BibleStored;
  }

  @override
  void update(void Function(BibleStoredBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BibleStored build() => _build();

  _$BibleStored _build() {
    final _$result = _$v ??
        _$BibleStored._(
          facts: BuiltValueNullFieldError.checkNotNull(
              facts, r'BibleStored', 'facts'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
