// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scene_plan.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ScenePlan extends ScenePlan {
  @override
  final BuiltList<String> beats;
  @override
  final String goal;
  @override
  final String pov;

  factory _$ScenePlan([void Function(ScenePlanBuilder)? updates]) =>
      (ScenePlanBuilder()..update(updates))._build();

  _$ScenePlan._({required this.beats, required this.goal, required this.pov})
      : super._();
  @override
  ScenePlan rebuild(void Function(ScenePlanBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ScenePlanBuilder toBuilder() => ScenePlanBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ScenePlan &&
        beats == other.beats &&
        goal == other.goal &&
        pov == other.pov;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, beats.hashCode);
    _$hash = $jc(_$hash, goal.hashCode);
    _$hash = $jc(_$hash, pov.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ScenePlan')
          ..add('beats', beats)
          ..add('goal', goal)
          ..add('pov', pov))
        .toString();
  }
}

class ScenePlanBuilder implements Builder<ScenePlan, ScenePlanBuilder> {
  _$ScenePlan? _$v;

  ListBuilder<String>? _beats;
  ListBuilder<String> get beats => _$this._beats ??= ListBuilder<String>();
  set beats(ListBuilder<String>? beats) => _$this._beats = beats;

  String? _goal;
  String? get goal => _$this._goal;
  set goal(String? goal) => _$this._goal = goal;

  String? _pov;
  String? get pov => _$this._pov;
  set pov(String? pov) => _$this._pov = pov;

  ScenePlanBuilder() {
    ScenePlan._defaults(this);
  }

  ScenePlanBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _beats = $v.beats.toBuilder();
      _goal = $v.goal;
      _pov = $v.pov;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ScenePlan other) {
    _$v = other as _$ScenePlan;
  }

  @override
  void update(void Function(ScenePlanBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ScenePlan build() => _build();

  _$ScenePlan _build() {
    _$ScenePlan _$result;
    try {
      _$result = _$v ??
          _$ScenePlan._(
            beats: beats.build(),
            goal: BuiltValueNullFieldError.checkNotNull(
                goal, r'ScenePlan', 'goal'),
            pov:
                BuiltValueNullFieldError.checkNotNull(pov, r'ScenePlan', 'pov'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'beats';
        beats.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ScenePlan', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
