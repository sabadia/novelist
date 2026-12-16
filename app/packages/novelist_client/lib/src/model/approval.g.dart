// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approval.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Approval extends Approval {
  @override
  final bool? approved;
  @override
  final String gate;

  factory _$Approval([void Function(ApprovalBuilder)? updates]) =>
      (ApprovalBuilder()..update(updates))._build();

  _$Approval._({this.approved, required this.gate}) : super._();
  @override
  Approval rebuild(void Function(ApprovalBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ApprovalBuilder toBuilder() => ApprovalBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Approval &&
        approved == other.approved &&
        gate == other.gate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, approved.hashCode);
    _$hash = $jc(_$hash, gate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Approval')
          ..add('approved', approved)
          ..add('gate', gate))
        .toString();
  }
}

class ApprovalBuilder implements Builder<Approval, ApprovalBuilder> {
  _$Approval? _$v;

  bool? _approved;
  bool? get approved => _$this._approved;
  set approved(bool? approved) => _$this._approved = approved;

  String? _gate;
  String? get gate => _$this._gate;
  set gate(String? gate) => _$this._gate = gate;

  ApprovalBuilder() {
    Approval._defaults(this);
  }

  ApprovalBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _approved = $v.approved;
      _gate = $v.gate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Approval other) {
    _$v = other as _$Approval;
  }

  @override
  void update(void Function(ApprovalBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Approval build() => _build();

  _$Approval _build() {
    final _$result = _$v ??
        _$Approval._(
          approved: approved,
          gate:
              BuiltValueNullFieldError.checkNotNull(gate, r'Approval', 'gate'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
