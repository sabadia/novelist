// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'revise_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReviseRequest extends ReviseRequest {
  @override
  final String? budgetUsd;

  factory _$ReviseRequest([void Function(ReviseRequestBuilder)? updates]) =>
      (ReviseRequestBuilder()..update(updates))._build();

  _$ReviseRequest._({this.budgetUsd}) : super._();
  @override
  ReviseRequest rebuild(void Function(ReviseRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReviseRequestBuilder toBuilder() => ReviseRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReviseRequest && budgetUsd == other.budgetUsd;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, budgetUsd.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReviseRequest')
          ..add('budgetUsd', budgetUsd))
        .toString();
  }
}

class ReviseRequestBuilder
    implements Builder<ReviseRequest, ReviseRequestBuilder> {
  _$ReviseRequest? _$v;

  String? _budgetUsd;
  String? get budgetUsd => _$this._budgetUsd;
  set budgetUsd(String? budgetUsd) => _$this._budgetUsd = budgetUsd;

  ReviseRequestBuilder() {
    ReviseRequest._defaults(this);
  }

  ReviseRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _budgetUsd = $v.budgetUsd;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReviseRequest other) {
    _$v = other as _$ReviseRequest;
  }

  @override
  void update(void Function(ReviseRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReviseRequest build() => _build();

  _$ReviseRequest _build() {
    final _$result = _$v ??
        _$ReviseRequest._(
          budgetUsd: budgetUsd,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
