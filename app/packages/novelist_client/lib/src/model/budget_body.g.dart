// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BudgetBody extends BudgetBody {
  @override
  final String? usd;

  factory _$BudgetBody([void Function(BudgetBodyBuilder)? updates]) =>
      (BudgetBodyBuilder()..update(updates))._build();

  _$BudgetBody._({this.usd}) : super._();
  @override
  BudgetBody rebuild(void Function(BudgetBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BudgetBodyBuilder toBuilder() => BudgetBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BudgetBody && usd == other.usd;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, usd.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BudgetBody')..add('usd', usd))
        .toString();
  }
}

class BudgetBodyBuilder implements Builder<BudgetBody, BudgetBodyBuilder> {
  _$BudgetBody? _$v;

  String? _usd;
  String? get usd => _$this._usd;
  set usd(String? usd) => _$this._usd = usd;

  BudgetBodyBuilder() {
    BudgetBody._defaults(this);
  }

  BudgetBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _usd = $v.usd;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BudgetBody other) {
    _$v = other as _$BudgetBody;
  }

  @override
  void update(void Function(BudgetBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BudgetBody build() => _build();

  _$BudgetBody _build() {
    final _$result = _$v ??
        _$BudgetBody._(
          usd: usd,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
