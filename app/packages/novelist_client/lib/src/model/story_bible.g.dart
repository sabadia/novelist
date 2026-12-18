// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'story_bible.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StoryBible extends StoryBible {
  @override
  final BuiltList<String> arcs;
  @override
  final BuiltList<CharacterSpec> characters;
  @override
  final BuiltList<FactSpec>? facts;
  @override
  final BuiltList<PlaceSpec> locations;
  @override
  final String premise;
  @override
  final String styleGuide;
  @override
  final BuiltList<String> worldRules;

  factory _$StoryBible([void Function(StoryBibleBuilder)? updates]) =>
      (StoryBibleBuilder()..update(updates))._build();

  _$StoryBible._(
      {required this.arcs,
      required this.characters,
      this.facts,
      required this.locations,
      required this.premise,
      required this.styleGuide,
      required this.worldRules})
      : super._();
  @override
  StoryBible rebuild(void Function(StoryBibleBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StoryBibleBuilder toBuilder() => StoryBibleBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StoryBible &&
        arcs == other.arcs &&
        characters == other.characters &&
        facts == other.facts &&
        locations == other.locations &&
        premise == other.premise &&
        styleGuide == other.styleGuide &&
        worldRules == other.worldRules;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, arcs.hashCode);
    _$hash = $jc(_$hash, characters.hashCode);
    _$hash = $jc(_$hash, facts.hashCode);
    _$hash = $jc(_$hash, locations.hashCode);
    _$hash = $jc(_$hash, premise.hashCode);
    _$hash = $jc(_$hash, styleGuide.hashCode);
    _$hash = $jc(_$hash, worldRules.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StoryBible')
          ..add('arcs', arcs)
          ..add('characters', characters)
          ..add('facts', facts)
          ..add('locations', locations)
          ..add('premise', premise)
          ..add('styleGuide', styleGuide)
          ..add('worldRules', worldRules))
        .toString();
  }
}

class StoryBibleBuilder implements Builder<StoryBible, StoryBibleBuilder> {
  _$StoryBible? _$v;

  ListBuilder<String>? _arcs;
  ListBuilder<String> get arcs => _$this._arcs ??= ListBuilder<String>();
  set arcs(ListBuilder<String>? arcs) => _$this._arcs = arcs;

  ListBuilder<CharacterSpec>? _characters;
  ListBuilder<CharacterSpec> get characters =>
      _$this._characters ??= ListBuilder<CharacterSpec>();
  set characters(ListBuilder<CharacterSpec>? characters) =>
      _$this._characters = characters;

  ListBuilder<FactSpec>? _facts;
  ListBuilder<FactSpec> get facts => _$this._facts ??= ListBuilder<FactSpec>();
  set facts(ListBuilder<FactSpec>? facts) => _$this._facts = facts;

  ListBuilder<PlaceSpec>? _locations;
  ListBuilder<PlaceSpec> get locations =>
      _$this._locations ??= ListBuilder<PlaceSpec>();
  set locations(ListBuilder<PlaceSpec>? locations) =>
      _$this._locations = locations;

  String? _premise;
  String? get premise => _$this._premise;
  set premise(String? premise) => _$this._premise = premise;

  String? _styleGuide;
  String? get styleGuide => _$this._styleGuide;
  set styleGuide(String? styleGuide) => _$this._styleGuide = styleGuide;

  ListBuilder<String>? _worldRules;
  ListBuilder<String> get worldRules =>
      _$this._worldRules ??= ListBuilder<String>();
  set worldRules(ListBuilder<String>? worldRules) =>
      _$this._worldRules = worldRules;

  StoryBibleBuilder() {
    StoryBible._defaults(this);
  }

  StoryBibleBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _arcs = $v.arcs.toBuilder();
      _characters = $v.characters.toBuilder();
      _facts = $v.facts?.toBuilder();
      _locations = $v.locations.toBuilder();
      _premise = $v.premise;
      _styleGuide = $v.styleGuide;
      _worldRules = $v.worldRules.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StoryBible other) {
    _$v = other as _$StoryBible;
  }

  @override
  void update(void Function(StoryBibleBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StoryBible build() => _build();

  _$StoryBible _build() {
    _$StoryBible _$result;
    try {
      _$result = _$v ??
          _$StoryBible._(
            arcs: arcs.build(),
            characters: characters.build(),
            facts: _facts?.build(),
            locations: locations.build(),
            premise: BuiltValueNullFieldError.checkNotNull(
                premise, r'StoryBible', 'premise'),
            styleGuide: BuiltValueNullFieldError.checkNotNull(
                styleGuide, r'StoryBible', 'styleGuide'),
            worldRules: worldRules.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'arcs';
        arcs.build();
        _$failedField = 'characters';
        characters.build();
        _$failedField = 'facts';
        _facts?.build();
        _$failedField = 'locations';
        locations.build();

        _$failedField = 'worldRules';
        worldRules.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'StoryBible', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
