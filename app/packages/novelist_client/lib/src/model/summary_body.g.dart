// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'summary_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SummaryBody extends SummaryBody {
  @override
  final String summary;

  factory _$SummaryBody([void Function(SummaryBodyBuilder)? updates]) =>
      (SummaryBodyBuilder()..update(updates))._build();

  _$SummaryBody._({required this.summary}) : super._();
  @override
  SummaryBody rebuild(void Function(SummaryBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SummaryBodyBuilder toBuilder() => SummaryBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SummaryBody && summary == other.summary;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, summary.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SummaryBody')
          ..add('summary', summary))
        .toString();
  }
}

class SummaryBodyBuilder implements Builder<SummaryBody, SummaryBodyBuilder> {
  _$SummaryBody? _$v;

  String? _summary;
  String? get summary => _$this._summary;
  set summary(String? summary) => _$this._summary = summary;

  SummaryBodyBuilder() {
    SummaryBody._defaults(this);
  }

  SummaryBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _summary = $v.summary;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SummaryBody other) {
    _$v = other as _$SummaryBody;
  }

  @override
  void update(void Function(SummaryBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SummaryBody build() => _build();

  _$SummaryBody _build() {
    final _$result = _$v ??
        _$SummaryBody._(
          summary: BuiltValueNullFieldError.checkNotNull(
              summary, r'SummaryBody', 'summary'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
