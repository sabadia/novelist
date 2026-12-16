// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generate_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const GenerateRequestGatesEnum _$generateRequestGatesEnum_scene =
    const GenerateRequestGatesEnum._('scene');
const GenerateRequestGatesEnum _$generateRequestGatesEnum_chapter =
    const GenerateRequestGatesEnum._('chapter');

GenerateRequestGatesEnum _$generateRequestGatesEnumValueOf(String name) {
  switch (name) {
    case 'scene':
      return _$generateRequestGatesEnum_scene;
    case 'chapter':
      return _$generateRequestGatesEnum_chapter;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<GenerateRequestGatesEnum> _$generateRequestGatesEnumValues =
    BuiltSet<GenerateRequestGatesEnum>(const <GenerateRequestGatesEnum>[
  _$generateRequestGatesEnum_scene,
  _$generateRequestGatesEnum_chapter,
]);

const GenerateRequestModeEnum _$generateRequestModeEnum_autonomous =
    const GenerateRequestModeEnum._('autonomous');
const GenerateRequestModeEnum _$generateRequestModeEnum_gated =
    const GenerateRequestModeEnum._('gated');
const GenerateRequestModeEnum _$generateRequestModeEnum_cowrite =
    const GenerateRequestModeEnum._('cowrite');

GenerateRequestModeEnum _$generateRequestModeEnumValueOf(String name) {
  switch (name) {
    case 'autonomous':
      return _$generateRequestModeEnum_autonomous;
    case 'gated':
      return _$generateRequestModeEnum_gated;
    case 'cowrite':
      return _$generateRequestModeEnum_cowrite;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<GenerateRequestModeEnum> _$generateRequestModeEnumValues =
    BuiltSet<GenerateRequestModeEnum>(const <GenerateRequestModeEnum>[
  _$generateRequestModeEnum_autonomous,
  _$generateRequestModeEnum_gated,
  _$generateRequestModeEnum_cowrite,
]);

Serializer<GenerateRequestGatesEnum> _$generateRequestGatesEnumSerializer =
    _$GenerateRequestGatesEnumSerializer();
Serializer<GenerateRequestModeEnum> _$generateRequestModeEnumSerializer =
    _$GenerateRequestModeEnumSerializer();

class _$GenerateRequestGatesEnumSerializer
    implements PrimitiveSerializer<GenerateRequestGatesEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'scene': 'scene',
    'chapter': 'chapter',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'scene': 'scene',
    'chapter': 'chapter',
  };

  @override
  final Iterable<Type> types = const <Type>[GenerateRequestGatesEnum];
  @override
  final String wireName = 'GenerateRequestGatesEnum';

  @override
  Object serialize(Serializers serializers, GenerateRequestGatesEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  GenerateRequestGatesEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      GenerateRequestGatesEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$GenerateRequestModeEnumSerializer
    implements PrimitiveSerializer<GenerateRequestModeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'autonomous': 'autonomous',
    'gated': 'gated',
    'cowrite': 'cowrite',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'autonomous': 'autonomous',
    'gated': 'gated',
    'cowrite': 'cowrite',
  };

  @override
  final Iterable<Type> types = const <Type>[GenerateRequestModeEnum];
  @override
  final String wireName = 'GenerateRequestModeEnum';

  @override
  Object serialize(Serializers serializers, GenerateRequestModeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  GenerateRequestModeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      GenerateRequestModeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$GenerateRequest extends GenerateRequest {
  @override
  final String? budgetUsd;
  @override
  final BuiltList<int>? chapters;
  @override
  final bool? forceEditor;
  @override
  final BuiltList<GenerateRequestGatesEnum>? gates;
  @override
  final GenerateRequestModeEnum? mode;

  factory _$GenerateRequest([void Function(GenerateRequestBuilder)? updates]) =>
      (GenerateRequestBuilder()..update(updates))._build();

  _$GenerateRequest._(
      {this.budgetUsd, this.chapters, this.forceEditor, this.gates, this.mode})
      : super._();
  @override
  GenerateRequest rebuild(void Function(GenerateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GenerateRequestBuilder toBuilder() => GenerateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GenerateRequest &&
        budgetUsd == other.budgetUsd &&
        chapters == other.chapters &&
        forceEditor == other.forceEditor &&
        gates == other.gates &&
        mode == other.mode;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, budgetUsd.hashCode);
    _$hash = $jc(_$hash, chapters.hashCode);
    _$hash = $jc(_$hash, forceEditor.hashCode);
    _$hash = $jc(_$hash, gates.hashCode);
    _$hash = $jc(_$hash, mode.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GenerateRequest')
          ..add('budgetUsd', budgetUsd)
          ..add('chapters', chapters)
          ..add('forceEditor', forceEditor)
          ..add('gates', gates)
          ..add('mode', mode))
        .toString();
  }
}

class GenerateRequestBuilder
    implements Builder<GenerateRequest, GenerateRequestBuilder> {
  _$GenerateRequest? _$v;

  String? _budgetUsd;
  String? get budgetUsd => _$this._budgetUsd;
  set budgetUsd(String? budgetUsd) => _$this._budgetUsd = budgetUsd;

  ListBuilder<int>? _chapters;
  ListBuilder<int> get chapters => _$this._chapters ??= ListBuilder<int>();
  set chapters(ListBuilder<int>? chapters) => _$this._chapters = chapters;

  bool? _forceEditor;
  bool? get forceEditor => _$this._forceEditor;
  set forceEditor(bool? forceEditor) => _$this._forceEditor = forceEditor;

  ListBuilder<GenerateRequestGatesEnum>? _gates;
  ListBuilder<GenerateRequestGatesEnum> get gates =>
      _$this._gates ??= ListBuilder<GenerateRequestGatesEnum>();
  set gates(ListBuilder<GenerateRequestGatesEnum>? gates) =>
      _$this._gates = gates;

  GenerateRequestModeEnum? _mode;
  GenerateRequestModeEnum? get mode => _$this._mode;
  set mode(GenerateRequestModeEnum? mode) => _$this._mode = mode;

  GenerateRequestBuilder() {
    GenerateRequest._defaults(this);
  }

  GenerateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _budgetUsd = $v.budgetUsd;
      _chapters = $v.chapters?.toBuilder();
      _forceEditor = $v.forceEditor;
      _gates = $v.gates?.toBuilder();
      _mode = $v.mode;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GenerateRequest other) {
    _$v = other as _$GenerateRequest;
  }

  @override
  void update(void Function(GenerateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GenerateRequest build() => _build();

  _$GenerateRequest _build() {
    _$GenerateRequest _$result;
    try {
      _$result = _$v ??
          _$GenerateRequest._(
            budgetUsd: budgetUsd,
            chapters: _chapters?.build(),
            forceEditor: forceEditor,
            gates: _gates?.build(),
            mode: mode,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'chapters';
        _chapters?.build();

        _$failedField = 'gates';
        _gates?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'GenerateRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
