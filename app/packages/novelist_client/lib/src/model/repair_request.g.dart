// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repair_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RepairRequest extends RepairRequest {
  @override
  final String? budgetUsd;
  @override
  final BuiltList<String>? sceneIds;

  factory _$RepairRequest([void Function(RepairRequestBuilder)? updates]) =>
      (RepairRequestBuilder()..update(updates))._build();

  _$RepairRequest._({this.budgetUsd, this.sceneIds}) : super._();
  @override
  RepairRequest rebuild(void Function(RepairRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RepairRequestBuilder toBuilder() => RepairRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RepairRequest &&
        budgetUsd == other.budgetUsd &&
        sceneIds == other.sceneIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, budgetUsd.hashCode);
    _$hash = $jc(_$hash, sceneIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RepairRequest')
          ..add('budgetUsd', budgetUsd)
          ..add('sceneIds', sceneIds))
        .toString();
  }
}

class RepairRequestBuilder
    implements Builder<RepairRequest, RepairRequestBuilder> {
  _$RepairRequest? _$v;

  String? _budgetUsd;
  String? get budgetUsd => _$this._budgetUsd;
  set budgetUsd(String? budgetUsd) => _$this._budgetUsd = budgetUsd;

  ListBuilder<String>? _sceneIds;
  ListBuilder<String> get sceneIds =>
      _$this._sceneIds ??= ListBuilder<String>();
  set sceneIds(ListBuilder<String>? sceneIds) => _$this._sceneIds = sceneIds;

  RepairRequestBuilder() {
    RepairRequest._defaults(this);
  }

  RepairRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _budgetUsd = $v.budgetUsd;
      _sceneIds = $v.sceneIds?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RepairRequest other) {
    _$v = other as _$RepairRequest;
  }

  @override
  void update(void Function(RepairRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RepairRequest build() => _build();

  _$RepairRequest _build() {
    _$RepairRequest _$result;
    try {
      _$result = _$v ??
          _$RepairRequest._(
            budgetUsd: budgetUsd,
            sceneIds: _sceneIds?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'sceneIds';
        _sceneIds?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RepairRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
