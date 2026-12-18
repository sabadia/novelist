// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finding.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Finding extends Finding {
  @override
  final bool? contradicts;
  @override
  final String evidence;
  @override
  final String reason;
  @override
  final String repair;

  factory _$Finding([void Function(FindingBuilder)? updates]) =>
      (FindingBuilder()..update(updates))._build();

  _$Finding._(
      {this.contradicts,
      required this.evidence,
      required this.reason,
      required this.repair})
      : super._();
  @override
  Finding rebuild(void Function(FindingBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FindingBuilder toBuilder() => FindingBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Finding &&
        contradicts == other.contradicts &&
        evidence == other.evidence &&
        reason == other.reason &&
        repair == other.repair;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, contradicts.hashCode);
    _$hash = $jc(_$hash, evidence.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jc(_$hash, repair.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Finding')
          ..add('contradicts', contradicts)
          ..add('evidence', evidence)
          ..add('reason', reason)
          ..add('repair', repair))
        .toString();
  }
}

class FindingBuilder implements Builder<Finding, FindingBuilder> {
  _$Finding? _$v;

  bool? _contradicts;
  bool? get contradicts => _$this._contradicts;
  set contradicts(bool? contradicts) => _$this._contradicts = contradicts;

  String? _evidence;
  String? get evidence => _$this._evidence;
  set evidence(String? evidence) => _$this._evidence = evidence;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  String? _repair;
  String? get repair => _$this._repair;
  set repair(String? repair) => _$this._repair = repair;

  FindingBuilder() {
    Finding._defaults(this);
  }

  FindingBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _contradicts = $v.contradicts;
      _evidence = $v.evidence;
      _reason = $v.reason;
      _repair = $v.repair;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Finding other) {
    _$v = other as _$Finding;
  }

  @override
  void update(void Function(FindingBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Finding build() => _build();

  _$Finding _build() {
    final _$result = _$v ??
        _$Finding._(
          contradicts: contradicts,
          evidence: BuiltValueNullFieldError.checkNotNull(
              evidence, r'Finding', 'evidence'),
          reason: BuiltValueNullFieldError.checkNotNull(
              reason, r'Finding', 'reason'),
          repair: BuiltValueNullFieldError.checkNotNull(
              repair, r'Finding', 'repair'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
