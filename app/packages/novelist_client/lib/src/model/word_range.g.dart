// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'word_range.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$WordRange extends WordRange {
  @override
  final int high;
  @override
  final int low;

  factory _$WordRange([void Function(WordRangeBuilder)? updates]) =>
      (WordRangeBuilder()..update(updates))._build();

  _$WordRange._({required this.high, required this.low}) : super._();
  @override
  WordRange rebuild(void Function(WordRangeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WordRangeBuilder toBuilder() => WordRangeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WordRange && high == other.high && low == other.low;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, high.hashCode);
    _$hash = $jc(_$hash, low.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WordRange')
          ..add('high', high)
          ..add('low', low))
        .toString();
  }
}

class WordRangeBuilder implements Builder<WordRange, WordRangeBuilder> {
  _$WordRange? _$v;

  int? _high;
  int? get high => _$this._high;
  set high(int? high) => _$this._high = high;

  int? _low;
  int? get low => _$this._low;
  set low(int? low) => _$this._low = low;

  WordRangeBuilder() {
    WordRange._defaults(this);
  }

  WordRangeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _high = $v.high;
      _low = $v.low;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WordRange other) {
    _$v = other as _$WordRange;
  }

  @override
  void update(void Function(WordRangeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WordRange build() => _build();

  _$WordRange _build() {
    final _$result = _$v ??
        _$WordRange._(
          high:
              BuiltValueNullFieldError.checkNotNull(high, r'WordRange', 'high'),
          low: BuiltValueNullFieldError.checkNotNull(low, r'WordRange', 'low'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
