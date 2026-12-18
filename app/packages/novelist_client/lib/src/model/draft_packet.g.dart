// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'draft_packet.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DraftPacket extends DraftPacket {
  @override
  final String addendum;
  @override
  final String contextBody;
  @override
  final String contextPrefix;
  @override
  final Task draft;
  @override
  final BuiltList<EntityRef> entities;
  @override
  final int? heat;
  @override
  final Manifest manifest;
  @override
  final BuiltList<String> onStage;
  @override
  final String plan;
  @override
  final BuiltList<JsonObject?> words;

  factory _$DraftPacket([void Function(DraftPacketBuilder)? updates]) =>
      (DraftPacketBuilder()..update(updates))._build();

  _$DraftPacket._(
      {required this.addendum,
      required this.contextBody,
      required this.contextPrefix,
      required this.draft,
      required this.entities,
      this.heat,
      required this.manifest,
      required this.onStage,
      required this.plan,
      required this.words})
      : super._();
  @override
  DraftPacket rebuild(void Function(DraftPacketBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DraftPacketBuilder toBuilder() => DraftPacketBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DraftPacket &&
        addendum == other.addendum &&
        contextBody == other.contextBody &&
        contextPrefix == other.contextPrefix &&
        draft == other.draft &&
        entities == other.entities &&
        heat == other.heat &&
        manifest == other.manifest &&
        onStage == other.onStage &&
        plan == other.plan &&
        words == other.words;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, addendum.hashCode);
    _$hash = $jc(_$hash, contextBody.hashCode);
    _$hash = $jc(_$hash, contextPrefix.hashCode);
    _$hash = $jc(_$hash, draft.hashCode);
    _$hash = $jc(_$hash, entities.hashCode);
    _$hash = $jc(_$hash, heat.hashCode);
    _$hash = $jc(_$hash, manifest.hashCode);
    _$hash = $jc(_$hash, onStage.hashCode);
    _$hash = $jc(_$hash, plan.hashCode);
    _$hash = $jc(_$hash, words.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DraftPacket')
          ..add('addendum', addendum)
          ..add('contextBody', contextBody)
          ..add('contextPrefix', contextPrefix)
          ..add('draft', draft)
          ..add('entities', entities)
          ..add('heat', heat)
          ..add('manifest', manifest)
          ..add('onStage', onStage)
          ..add('plan', plan)
          ..add('words', words))
        .toString();
  }
}

class DraftPacketBuilder implements Builder<DraftPacket, DraftPacketBuilder> {
  _$DraftPacket? _$v;

  String? _addendum;
  String? get addendum => _$this._addendum;
  set addendum(String? addendum) => _$this._addendum = addendum;

  String? _contextBody;
  String? get contextBody => _$this._contextBody;
  set contextBody(String? contextBody) => _$this._contextBody = contextBody;

  String? _contextPrefix;
  String? get contextPrefix => _$this._contextPrefix;
  set contextPrefix(String? contextPrefix) =>
      _$this._contextPrefix = contextPrefix;

  TaskBuilder? _draft;
  TaskBuilder get draft => _$this._draft ??= TaskBuilder();
  set draft(TaskBuilder? draft) => _$this._draft = draft;

  ListBuilder<EntityRef>? _entities;
  ListBuilder<EntityRef> get entities =>
      _$this._entities ??= ListBuilder<EntityRef>();
  set entities(ListBuilder<EntityRef>? entities) => _$this._entities = entities;

  int? _heat;
  int? get heat => _$this._heat;
  set heat(int? heat) => _$this._heat = heat;

  ManifestBuilder? _manifest;
  ManifestBuilder get manifest => _$this._manifest ??= ManifestBuilder();
  set manifest(ManifestBuilder? manifest) => _$this._manifest = manifest;

  ListBuilder<String>? _onStage;
  ListBuilder<String> get onStage => _$this._onStage ??= ListBuilder<String>();
  set onStage(ListBuilder<String>? onStage) => _$this._onStage = onStage;

  String? _plan;
  String? get plan => _$this._plan;
  set plan(String? plan) => _$this._plan = plan;

  ListBuilder<JsonObject?>? _words;
  ListBuilder<JsonObject?> get words =>
      _$this._words ??= ListBuilder<JsonObject?>();
  set words(ListBuilder<JsonObject?>? words) => _$this._words = words;

  DraftPacketBuilder() {
    DraftPacket._defaults(this);
  }

  DraftPacketBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _addendum = $v.addendum;
      _contextBody = $v.contextBody;
      _contextPrefix = $v.contextPrefix;
      _draft = $v.draft.toBuilder();
      _entities = $v.entities.toBuilder();
      _heat = $v.heat;
      _manifest = $v.manifest.toBuilder();
      _onStage = $v.onStage.toBuilder();
      _plan = $v.plan;
      _words = $v.words.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DraftPacket other) {
    _$v = other as _$DraftPacket;
  }

  @override
  void update(void Function(DraftPacketBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DraftPacket build() => _build();

  _$DraftPacket _build() {
    _$DraftPacket _$result;
    try {
      _$result = _$v ??
          _$DraftPacket._(
            addendum: BuiltValueNullFieldError.checkNotNull(
                addendum, r'DraftPacket', 'addendum'),
            contextBody: BuiltValueNullFieldError.checkNotNull(
                contextBody, r'DraftPacket', 'contextBody'),
            contextPrefix: BuiltValueNullFieldError.checkNotNull(
                contextPrefix, r'DraftPacket', 'contextPrefix'),
            draft: draft.build(),
            entities: entities.build(),
            heat: heat,
            manifest: manifest.build(),
            onStage: onStage.build(),
            plan: BuiltValueNullFieldError.checkNotNull(
                plan, r'DraftPacket', 'plan'),
            words: words.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'draft';
        draft.build();
        _$failedField = 'entities';
        entities.build();

        _$failedField = 'manifest';
        manifest.build();
        _$failedField = 'onStage';
        onStage.build();

        _$failedField = 'words';
        words.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'DraftPacket', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
