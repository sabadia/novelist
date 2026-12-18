// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playbook.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Playbook extends Playbook {
  @override
  final String addendum;
  @override
  final String instructions;
  @override
  final String language;
  @override
  final BuiltMap<String, JsonObject?> outputSchema;
  @override
  final NovelistApplicationRoutingRole role;
  @override
  final String? task;

  factory _$Playbook([void Function(PlaybookBuilder)? updates]) =>
      (PlaybookBuilder()..update(updates))._build();

  _$Playbook._(
      {required this.addendum,
      required this.instructions,
      required this.language,
      required this.outputSchema,
      required this.role,
      this.task})
      : super._();
  @override
  Playbook rebuild(void Function(PlaybookBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlaybookBuilder toBuilder() => PlaybookBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Playbook &&
        addendum == other.addendum &&
        instructions == other.instructions &&
        language == other.language &&
        outputSchema == other.outputSchema &&
        role == other.role &&
        task == other.task;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, addendum.hashCode);
    _$hash = $jc(_$hash, instructions.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, outputSchema.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, task.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Playbook')
          ..add('addendum', addendum)
          ..add('instructions', instructions)
          ..add('language', language)
          ..add('outputSchema', outputSchema)
          ..add('role', role)
          ..add('task', task))
        .toString();
  }
}

class PlaybookBuilder implements Builder<Playbook, PlaybookBuilder> {
  _$Playbook? _$v;

  String? _addendum;
  String? get addendum => _$this._addendum;
  set addendum(String? addendum) => _$this._addendum = addendum;

  String? _instructions;
  String? get instructions => _$this._instructions;
  set instructions(String? instructions) => _$this._instructions = instructions;

  String? _language;
  String? get language => _$this._language;
  set language(String? language) => _$this._language = language;

  MapBuilder<String, JsonObject?>? _outputSchema;
  MapBuilder<String, JsonObject?> get outputSchema =>
      _$this._outputSchema ??= MapBuilder<String, JsonObject?>();
  set outputSchema(MapBuilder<String, JsonObject?>? outputSchema) =>
      _$this._outputSchema = outputSchema;

  NovelistApplicationRoutingRole? _role;
  NovelistApplicationRoutingRole? get role => _$this._role;
  set role(NovelistApplicationRoutingRole? role) => _$this._role = role;

  String? _task;
  String? get task => _$this._task;
  set task(String? task) => _$this._task = task;

  PlaybookBuilder() {
    Playbook._defaults(this);
  }

  PlaybookBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _addendum = $v.addendum;
      _instructions = $v.instructions;
      _language = $v.language;
      _outputSchema = $v.outputSchema.toBuilder();
      _role = $v.role;
      _task = $v.task;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Playbook other) {
    _$v = other as _$Playbook;
  }

  @override
  void update(void Function(PlaybookBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Playbook build() => _build();

  _$Playbook _build() {
    _$Playbook _$result;
    try {
      _$result = _$v ??
          _$Playbook._(
            addendum: BuiltValueNullFieldError.checkNotNull(
                addendum, r'Playbook', 'addendum'),
            instructions: BuiltValueNullFieldError.checkNotNull(
                instructions, r'Playbook', 'instructions'),
            language: BuiltValueNullFieldError.checkNotNull(
                language, r'Playbook', 'language'),
            outputSchema: outputSchema.build(),
            role: BuiltValueNullFieldError.checkNotNull(
                role, r'Playbook', 'role'),
            task: task,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'outputSchema';
        outputSchema.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Playbook', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
