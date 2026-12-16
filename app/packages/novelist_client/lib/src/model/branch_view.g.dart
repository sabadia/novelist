// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BranchView extends BranchView {
  @override
  final DateTime? createdAt;
  @override
  final int? forkedAtScene;
  @override
  final String id;
  @override
  final String name;
  @override
  final String? parent;
  @override
  final int scenesWithProse;

  factory _$BranchView([void Function(BranchViewBuilder)? updates]) =>
      (BranchViewBuilder()..update(updates))._build();

  _$BranchView._(
      {this.createdAt,
      this.forkedAtScene,
      required this.id,
      required this.name,
      this.parent,
      required this.scenesWithProse})
      : super._();
  @override
  BranchView rebuild(void Function(BranchViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BranchViewBuilder toBuilder() => BranchViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BranchView &&
        createdAt == other.createdAt &&
        forkedAtScene == other.forkedAtScene &&
        id == other.id &&
        name == other.name &&
        parent == other.parent &&
        scenesWithProse == other.scenesWithProse;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, forkedAtScene.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, parent.hashCode);
    _$hash = $jc(_$hash, scenesWithProse.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BranchView')
          ..add('createdAt', createdAt)
          ..add('forkedAtScene', forkedAtScene)
          ..add('id', id)
          ..add('name', name)
          ..add('parent', parent)
          ..add('scenesWithProse', scenesWithProse))
        .toString();
  }
}

class BranchViewBuilder implements Builder<BranchView, BranchViewBuilder> {
  _$BranchView? _$v;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  int? _forkedAtScene;
  int? get forkedAtScene => _$this._forkedAtScene;
  set forkedAtScene(int? forkedAtScene) =>
      _$this._forkedAtScene = forkedAtScene;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _parent;
  String? get parent => _$this._parent;
  set parent(String? parent) => _$this._parent = parent;

  int? _scenesWithProse;
  int? get scenesWithProse => _$this._scenesWithProse;
  set scenesWithProse(int? scenesWithProse) =>
      _$this._scenesWithProse = scenesWithProse;

  BranchViewBuilder() {
    BranchView._defaults(this);
  }

  BranchViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _createdAt = $v.createdAt;
      _forkedAtScene = $v.forkedAtScene;
      _id = $v.id;
      _name = $v.name;
      _parent = $v.parent;
      _scenesWithProse = $v.scenesWithProse;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BranchView other) {
    _$v = other as _$BranchView;
  }

  @override
  void update(void Function(BranchViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BranchView build() => _build();

  _$BranchView _build() {
    final _$result = _$v ??
        _$BranchView._(
          createdAt: createdAt,
          forkedAtScene: forkedAtScene,
          id: BuiltValueNullFieldError.checkNotNull(id, r'BranchView', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'BranchView', 'name'),
          parent: parent,
          scenesWithProse: BuiltValueNullFieldError.checkNotNull(
              scenesWithProse, r'BranchView', 'scenesWithProse'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
