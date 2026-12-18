// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scene_brief.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SceneBrief extends SceneBrief {
  @override
  final String addendum;
  @override
  final String chapterOutline;
  @override
  final String chapterTitle;
  @override
  final BuiltList<EntityRef> entities;
  @override
  final bool hasProse;
  @override
  final String? headRevisionId;
  @override
  final int? heat;
  @override
  final String language;
  @override
  final int ordinal;
  @override
  final Task plan;
  @override
  final BuiltMap<String, JsonObject?> planSchema;
  @override
  final String sceneBrief;
  @override
  final String sceneId;

  factory _$SceneBrief([void Function(SceneBriefBuilder)? updates]) =>
      (SceneBriefBuilder()..update(updates))._build();

  _$SceneBrief._(
      {required this.addendum,
      required this.chapterOutline,
      required this.chapterTitle,
      required this.entities,
      required this.hasProse,
      this.headRevisionId,
      this.heat,
      required this.language,
      required this.ordinal,
      required this.plan,
      required this.planSchema,
      required this.sceneBrief,
      required this.sceneId})
      : super._();
  @override
  SceneBrief rebuild(void Function(SceneBriefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SceneBriefBuilder toBuilder() => SceneBriefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SceneBrief &&
        addendum == other.addendum &&
        chapterOutline == other.chapterOutline &&
        chapterTitle == other.chapterTitle &&
        entities == other.entities &&
        hasProse == other.hasProse &&
        headRevisionId == other.headRevisionId &&
        heat == other.heat &&
        language == other.language &&
        ordinal == other.ordinal &&
        plan == other.plan &&
        planSchema == other.planSchema &&
        sceneBrief == other.sceneBrief &&
        sceneId == other.sceneId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, addendum.hashCode);
    _$hash = $jc(_$hash, chapterOutline.hashCode);
    _$hash = $jc(_$hash, chapterTitle.hashCode);
    _$hash = $jc(_$hash, entities.hashCode);
    _$hash = $jc(_$hash, hasProse.hashCode);
    _$hash = $jc(_$hash, headRevisionId.hashCode);
    _$hash = $jc(_$hash, heat.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, ordinal.hashCode);
    _$hash = $jc(_$hash, plan.hashCode);
    _$hash = $jc(_$hash, planSchema.hashCode);
    _$hash = $jc(_$hash, sceneBrief.hashCode);
    _$hash = $jc(_$hash, sceneId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SceneBrief')
          ..add('addendum', addendum)
          ..add('chapterOutline', chapterOutline)
          ..add('chapterTitle', chapterTitle)
          ..add('entities', entities)
          ..add('hasProse', hasProse)
          ..add('headRevisionId', headRevisionId)
          ..add('heat', heat)
          ..add('language', language)
          ..add('ordinal', ordinal)
          ..add('plan', plan)
          ..add('planSchema', planSchema)
          ..add('sceneBrief', sceneBrief)
          ..add('sceneId', sceneId))
        .toString();
  }
}

class SceneBriefBuilder implements Builder<SceneBrief, SceneBriefBuilder> {
  _$SceneBrief? _$v;

  String? _addendum;
  String? get addendum => _$this._addendum;
  set addendum(String? addendum) => _$this._addendum = addendum;

  String? _chapterOutline;
  String? get chapterOutline => _$this._chapterOutline;
  set chapterOutline(String? chapterOutline) =>
      _$this._chapterOutline = chapterOutline;

  String? _chapterTitle;
  String? get chapterTitle => _$this._chapterTitle;
  set chapterTitle(String? chapterTitle) => _$this._chapterTitle = chapterTitle;

  ListBuilder<EntityRef>? _entities;
  ListBuilder<EntityRef> get entities =>
      _$this._entities ??= ListBuilder<EntityRef>();
  set entities(ListBuilder<EntityRef>? entities) => _$this._entities = entities;

  bool? _hasProse;
  bool? get hasProse => _$this._hasProse;
  set hasProse(bool? hasProse) => _$this._hasProse = hasProse;

  String? _headRevisionId;
  String? get headRevisionId => _$this._headRevisionId;
  set headRevisionId(String? headRevisionId) =>
      _$this._headRevisionId = headRevisionId;

  int? _heat;
  int? get heat => _$this._heat;
  set heat(int? heat) => _$this._heat = heat;

  String? _language;
  String? get language => _$this._language;
  set language(String? language) => _$this._language = language;

  int? _ordinal;
  int? get ordinal => _$this._ordinal;
  set ordinal(int? ordinal) => _$this._ordinal = ordinal;

  TaskBuilder? _plan;
  TaskBuilder get plan => _$this._plan ??= TaskBuilder();
  set plan(TaskBuilder? plan) => _$this._plan = plan;

  MapBuilder<String, JsonObject?>? _planSchema;
  MapBuilder<String, JsonObject?> get planSchema =>
      _$this._planSchema ??= MapBuilder<String, JsonObject?>();
  set planSchema(MapBuilder<String, JsonObject?>? planSchema) =>
      _$this._planSchema = planSchema;

  String? _sceneBrief;
  String? get sceneBrief => _$this._sceneBrief;
  set sceneBrief(String? sceneBrief) => _$this._sceneBrief = sceneBrief;

  String? _sceneId;
  String? get sceneId => _$this._sceneId;
  set sceneId(String? sceneId) => _$this._sceneId = sceneId;

  SceneBriefBuilder() {
    SceneBrief._defaults(this);
  }

  SceneBriefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _addendum = $v.addendum;
      _chapterOutline = $v.chapterOutline;
      _chapterTitle = $v.chapterTitle;
      _entities = $v.entities.toBuilder();
      _hasProse = $v.hasProse;
      _headRevisionId = $v.headRevisionId;
      _heat = $v.heat;
      _language = $v.language;
      _ordinal = $v.ordinal;
      _plan = $v.plan.toBuilder();
      _planSchema = $v.planSchema.toBuilder();
      _sceneBrief = $v.sceneBrief;
      _sceneId = $v.sceneId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SceneBrief other) {
    _$v = other as _$SceneBrief;
  }

  @override
  void update(void Function(SceneBriefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SceneBrief build() => _build();

  _$SceneBrief _build() {
    _$SceneBrief _$result;
    try {
      _$result = _$v ??
          _$SceneBrief._(
            addendum: BuiltValueNullFieldError.checkNotNull(
                addendum, r'SceneBrief', 'addendum'),
            chapterOutline: BuiltValueNullFieldError.checkNotNull(
                chapterOutline, r'SceneBrief', 'chapterOutline'),
            chapterTitle: BuiltValueNullFieldError.checkNotNull(
                chapterTitle, r'SceneBrief', 'chapterTitle'),
            entities: entities.build(),
            hasProse: BuiltValueNullFieldError.checkNotNull(
                hasProse, r'SceneBrief', 'hasProse'),
            headRevisionId: headRevisionId,
            heat: heat,
            language: BuiltValueNullFieldError.checkNotNull(
                language, r'SceneBrief', 'language'),
            ordinal: BuiltValueNullFieldError.checkNotNull(
                ordinal, r'SceneBrief', 'ordinal'),
            plan: plan.build(),
            planSchema: planSchema.build(),
            sceneBrief: BuiltValueNullFieldError.checkNotNull(
                sceneBrief, r'SceneBrief', 'sceneBrief'),
            sceneId: BuiltValueNullFieldError.checkNotNull(
                sceneId, r'SceneBrief', 'sceneId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'entities';
        entities.build();

        _$failedField = 'plan';
        plan.build();
        _$failedField = 'planSchema';
        planSchema.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SceneBrief', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
