// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BranchCreate extends BranchCreate {
  @override
  final int? atScene;
  @override
  final String? fromBranch;
  @override
  final String name;

  factory _$BranchCreate([void Function(BranchCreateBuilder)? updates]) =>
      (BranchCreateBuilder()..update(updates))._build();

  _$BranchCreate._({this.atScene, this.fromBranch, required this.name})
      : super._();
  @override
  BranchCreate rebuild(void Function(BranchCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BranchCreateBuilder toBuilder() => BranchCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BranchCreate &&
        atScene == other.atScene &&
        fromBranch == other.fromBranch &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, atScene.hashCode);
    _$hash = $jc(_$hash, fromBranch.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BranchCreate')
          ..add('atScene', atScene)
          ..add('fromBranch', fromBranch)
          ..add('name', name))
        .toString();
  }
}

class BranchCreateBuilder
    implements Builder<BranchCreate, BranchCreateBuilder> {
  _$BranchCreate? _$v;

  int? _atScene;
  int? get atScene => _$this._atScene;
  set atScene(int? atScene) => _$this._atScene = atScene;

  String? _fromBranch;
  String? get fromBranch => _$this._fromBranch;
  set fromBranch(String? fromBranch) => _$this._fromBranch = fromBranch;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  BranchCreateBuilder() {
    BranchCreate._defaults(this);
  }

  BranchCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _atScene = $v.atScene;
      _fromBranch = $v.fromBranch;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BranchCreate other) {
    _$v = other as _$BranchCreate;
  }

  @override
  void update(void Function(BranchCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BranchCreate build() => _build();

  _$BranchCreate _build() {
    final _$result = _$v ??
        _$BranchCreate._(
          atScene: atScene,
          fromBranch: fromBranch,
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'BranchCreate', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
