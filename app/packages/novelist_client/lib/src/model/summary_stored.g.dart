// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'summary_stored.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SummaryStored extends SummaryStored {
  @override
  final String chapterId;

  factory _$SummaryStored([void Function(SummaryStoredBuilder)? updates]) =>
      (SummaryStoredBuilder()..update(updates))._build();

  _$SummaryStored._({required this.chapterId}) : super._();
  @override
  SummaryStored rebuild(void Function(SummaryStoredBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SummaryStoredBuilder toBuilder() => SummaryStoredBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SummaryStored && chapterId == other.chapterId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, chapterId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SummaryStored')
          ..add('chapterId', chapterId))
        .toString();
  }
}

class SummaryStoredBuilder
    implements Builder<SummaryStored, SummaryStoredBuilder> {
  _$SummaryStored? _$v;

  String? _chapterId;
  String? get chapterId => _$this._chapterId;
  set chapterId(String? chapterId) => _$this._chapterId = chapterId;

  SummaryStoredBuilder() {
    SummaryStored._defaults(this);
  }

  SummaryStoredBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _chapterId = $v.chapterId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SummaryStored other) {
    _$v = other as _$SummaryStored;
  }

  @override
  void update(void Function(SummaryStoredBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SummaryStored build() => _build();

  _$SummaryStored _build() {
    final _$result = _$v ??
        _$SummaryStored._(
          chapterId: BuiltValueNullFieldError.checkNotNull(
              chapterId, r'SummaryStored', 'chapterId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
