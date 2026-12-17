// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scene_patch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ScenePatch extends ScenePatch {
  @override
  final String? brief;
  @override
  final int? heat;

  factory _$ScenePatch([void Function(ScenePatchBuilder)? updates]) =>
      (ScenePatchBuilder()..update(updates))._build();

  _$ScenePatch._({this.brief, this.heat}) : super._();
  @override
  ScenePatch rebuild(void Function(ScenePatchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ScenePatchBuilder toBuilder() => ScenePatchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ScenePatch && brief == other.brief && heat == other.heat;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, brief.hashCode);
    _$hash = $jc(_$hash, heat.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ScenePatch')
          ..add('brief', brief)
          ..add('heat', heat))
        .toString();
  }
}

class ScenePatchBuilder implements Builder<ScenePatch, ScenePatchBuilder> {
  _$ScenePatch? _$v;

  String? _brief;
  String? get brief => _$this._brief;
  set brief(String? brief) => _$this._brief = brief;

  int? _heat;
  int? get heat => _$this._heat;
  set heat(int? heat) => _$this._heat = heat;

  ScenePatchBuilder() {
    ScenePatch._defaults(this);
  }

  ScenePatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _brief = $v.brief;
      _heat = $v.heat;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ScenePatch other) {
    _$v = other as _$ScenePatch;
  }

  @override
  void update(void Function(ScenePatchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ScenePatch build() => _build();

  _$ScenePatch _build() {
    final _$result = _$v ??
        _$ScenePatch._(
          brief: brief,
          heat: heat,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
