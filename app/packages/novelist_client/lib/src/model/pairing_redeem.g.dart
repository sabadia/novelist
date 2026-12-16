// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pairing_redeem.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PairingRedeem extends PairingRedeem {
  @override
  final String code;

  factory _$PairingRedeem([void Function(PairingRedeemBuilder)? updates]) =>
      (PairingRedeemBuilder()..update(updates))._build();

  _$PairingRedeem._({required this.code}) : super._();
  @override
  PairingRedeem rebuild(void Function(PairingRedeemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PairingRedeemBuilder toBuilder() => PairingRedeemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PairingRedeem && code == other.code;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PairingRedeem')..add('code', code))
        .toString();
  }
}

class PairingRedeemBuilder
    implements Builder<PairingRedeem, PairingRedeemBuilder> {
  _$PairingRedeem? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  PairingRedeemBuilder() {
    PairingRedeem._defaults(this);
  }

  PairingRedeemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PairingRedeem other) {
    _$v = other as _$PairingRedeem;
  }

  @override
  void update(void Function(PairingRedeemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PairingRedeem build() => _build();

  _$PairingRedeem _build() {
    final _$result = _$v ??
        _$PairingRedeem._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'PairingRedeem', 'code'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
