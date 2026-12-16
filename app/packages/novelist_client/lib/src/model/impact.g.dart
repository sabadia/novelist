// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'impact.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Impact extends Impact {
  @override
  final BuiltList<String> chaptersWithStaleSummaries;
  @override
  final BuiltList<StaleSceneView> scenes;

  factory _$Impact([void Function(ImpactBuilder)? updates]) =>
      (ImpactBuilder()..update(updates))._build();

  _$Impact._({required this.chaptersWithStaleSummaries, required this.scenes})
      : super._();
  @override
  Impact rebuild(void Function(ImpactBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImpactBuilder toBuilder() => ImpactBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Impact &&
        chaptersWithStaleSummaries == other.chaptersWithStaleSummaries &&
        scenes == other.scenes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, chaptersWithStaleSummaries.hashCode);
    _$hash = $jc(_$hash, scenes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Impact')
          ..add('chaptersWithStaleSummaries', chaptersWithStaleSummaries)
          ..add('scenes', scenes))
        .toString();
  }
}

class ImpactBuilder implements Builder<Impact, ImpactBuilder> {
  _$Impact? _$v;

  ListBuilder<String>? _chaptersWithStaleSummaries;
  ListBuilder<String> get chaptersWithStaleSummaries =>
      _$this._chaptersWithStaleSummaries ??= ListBuilder<String>();
  set chaptersWithStaleSummaries(
          ListBuilder<String>? chaptersWithStaleSummaries) =>
      _$this._chaptersWithStaleSummaries = chaptersWithStaleSummaries;

  ListBuilder<StaleSceneView>? _scenes;
  ListBuilder<StaleSceneView> get scenes =>
      _$this._scenes ??= ListBuilder<StaleSceneView>();
  set scenes(ListBuilder<StaleSceneView>? scenes) => _$this._scenes = scenes;

  ImpactBuilder() {
    Impact._defaults(this);
  }

  ImpactBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _chaptersWithStaleSummaries = $v.chaptersWithStaleSummaries.toBuilder();
      _scenes = $v.scenes.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Impact other) {
    _$v = other as _$Impact;
  }

  @override
  void update(void Function(ImpactBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Impact build() => _build();

  _$Impact _build() {
    _$Impact _$result;
    try {
      _$result = _$v ??
          _$Impact._(
            chaptersWithStaleSummaries: chaptersWithStaleSummaries.build(),
            scenes: scenes.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'chaptersWithStaleSummaries';
        chaptersWithStaleSummaries.build();
        _$failedField = 'scenes';
        scenes.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Impact', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
