// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scene_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SceneCreate extends SceneCreate {
  @override
  final String? brief;

  factory _$SceneCreate([void Function(SceneCreateBuilder)? updates]) =>
      (SceneCreateBuilder()..update(updates))._build();

  _$SceneCreate._({this.brief}) : super._();
  @override
  SceneCreate rebuild(void Function(SceneCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SceneCreateBuilder toBuilder() => SceneCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SceneCreate && brief == other.brief;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, brief.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SceneCreate')..add('brief', brief))
        .toString();
  }
}

class SceneCreateBuilder implements Builder<SceneCreate, SceneCreateBuilder> {
  _$SceneCreate? _$v;

  String? _brief;
  String? get brief => _$this._brief;
  set brief(String? brief) => _$this._brief = brief;

  SceneCreateBuilder() {
    SceneCreate._defaults(this);
  }

  SceneCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _brief = $v.brief;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SceneCreate other) {
    _$v = other as _$SceneCreate;
  }

  @override
  void update(void Function(SceneCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SceneCreate build() => _build();

  _$SceneCreate _build() {
    final _$result = _$v ??
        _$SceneCreate._(
          brief: brief,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
