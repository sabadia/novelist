// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_entry.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ModelEntryStructuredOutputEnum _$modelEntryStructuredOutputEnum_tool =
    const ModelEntryStructuredOutputEnum._('tool');
const ModelEntryStructuredOutputEnum _$modelEntryStructuredOutputEnum_prompted =
    const ModelEntryStructuredOutputEnum._('prompted');

ModelEntryStructuredOutputEnum _$modelEntryStructuredOutputEnumValueOf(
    String name) {
  switch (name) {
    case 'tool':
      return _$modelEntryStructuredOutputEnum_tool;
    case 'prompted':
      return _$modelEntryStructuredOutputEnum_prompted;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ModelEntryStructuredOutputEnum>
    _$modelEntryStructuredOutputEnumValues = BuiltSet<
        ModelEntryStructuredOutputEnum>(const <ModelEntryStructuredOutputEnum>[
  _$modelEntryStructuredOutputEnum_tool,
  _$modelEntryStructuredOutputEnum_prompted,
]);

Serializer<ModelEntryStructuredOutputEnum>
    _$modelEntryStructuredOutputEnumSerializer =
    _$ModelEntryStructuredOutputEnumSerializer();

class _$ModelEntryStructuredOutputEnumSerializer
    implements PrimitiveSerializer<ModelEntryStructuredOutputEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'tool': 'tool',
    'prompted': 'prompted',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'tool': 'tool',
    'prompted': 'prompted',
  };

  @override
  final Iterable<Type> types = const <Type>[ModelEntryStructuredOutputEnum];
  @override
  final String wireName = 'ModelEntryStructuredOutputEnum';

  @override
  Object serialize(
          Serializers serializers, ModelEntryStructuredOutputEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ModelEntryStructuredOutputEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ModelEntryStructuredOutputEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ModelEntry extends ModelEntry {
  @override
  final String? batchCostFactor;
  @override
  final String? inputUsdPerMtok;
  @override
  final String model;
  @override
  final String? outputUsdPerMtok;
  @override
  final String? priceRef;
  @override
  final String providerId;
  @override
  final bool? reasoningInOutput;
  @override
  final ModelEntryStructuredOutputEnum? structuredOutput;
  @override
  final bool? uncensored;

  factory _$ModelEntry([void Function(ModelEntryBuilder)? updates]) =>
      (ModelEntryBuilder()..update(updates))._build();

  _$ModelEntry._(
      {this.batchCostFactor,
      this.inputUsdPerMtok,
      required this.model,
      this.outputUsdPerMtok,
      this.priceRef,
      required this.providerId,
      this.reasoningInOutput,
      this.structuredOutput,
      this.uncensored})
      : super._();
  @override
  ModelEntry rebuild(void Function(ModelEntryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelEntryBuilder toBuilder() => ModelEntryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelEntry &&
        batchCostFactor == other.batchCostFactor &&
        inputUsdPerMtok == other.inputUsdPerMtok &&
        model == other.model &&
        outputUsdPerMtok == other.outputUsdPerMtok &&
        priceRef == other.priceRef &&
        providerId == other.providerId &&
        reasoningInOutput == other.reasoningInOutput &&
        structuredOutput == other.structuredOutput &&
        uncensored == other.uncensored;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, batchCostFactor.hashCode);
    _$hash = $jc(_$hash, inputUsdPerMtok.hashCode);
    _$hash = $jc(_$hash, model.hashCode);
    _$hash = $jc(_$hash, outputUsdPerMtok.hashCode);
    _$hash = $jc(_$hash, priceRef.hashCode);
    _$hash = $jc(_$hash, providerId.hashCode);
    _$hash = $jc(_$hash, reasoningInOutput.hashCode);
    _$hash = $jc(_$hash, structuredOutput.hashCode);
    _$hash = $jc(_$hash, uncensored.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelEntry')
          ..add('batchCostFactor', batchCostFactor)
          ..add('inputUsdPerMtok', inputUsdPerMtok)
          ..add('model', model)
          ..add('outputUsdPerMtok', outputUsdPerMtok)
          ..add('priceRef', priceRef)
          ..add('providerId', providerId)
          ..add('reasoningInOutput', reasoningInOutput)
          ..add('structuredOutput', structuredOutput)
          ..add('uncensored', uncensored))
        .toString();
  }
}

class ModelEntryBuilder implements Builder<ModelEntry, ModelEntryBuilder> {
  _$ModelEntry? _$v;

  String? _batchCostFactor;
  String? get batchCostFactor => _$this._batchCostFactor;
  set batchCostFactor(String? batchCostFactor) =>
      _$this._batchCostFactor = batchCostFactor;

  String? _inputUsdPerMtok;
  String? get inputUsdPerMtok => _$this._inputUsdPerMtok;
  set inputUsdPerMtok(String? inputUsdPerMtok) =>
      _$this._inputUsdPerMtok = inputUsdPerMtok;

  String? _model;
  String? get model => _$this._model;
  set model(String? model) => _$this._model = model;

  String? _outputUsdPerMtok;
  String? get outputUsdPerMtok => _$this._outputUsdPerMtok;
  set outputUsdPerMtok(String? outputUsdPerMtok) =>
      _$this._outputUsdPerMtok = outputUsdPerMtok;

  String? _priceRef;
  String? get priceRef => _$this._priceRef;
  set priceRef(String? priceRef) => _$this._priceRef = priceRef;

  String? _providerId;
  String? get providerId => _$this._providerId;
  set providerId(String? providerId) => _$this._providerId = providerId;

  bool? _reasoningInOutput;
  bool? get reasoningInOutput => _$this._reasoningInOutput;
  set reasoningInOutput(bool? reasoningInOutput) =>
      _$this._reasoningInOutput = reasoningInOutput;

  ModelEntryStructuredOutputEnum? _structuredOutput;
  ModelEntryStructuredOutputEnum? get structuredOutput =>
      _$this._structuredOutput;
  set structuredOutput(ModelEntryStructuredOutputEnum? structuredOutput) =>
      _$this._structuredOutput = structuredOutput;

  bool? _uncensored;
  bool? get uncensored => _$this._uncensored;
  set uncensored(bool? uncensored) => _$this._uncensored = uncensored;

  ModelEntryBuilder() {
    ModelEntry._defaults(this);
  }

  ModelEntryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _batchCostFactor = $v.batchCostFactor;
      _inputUsdPerMtok = $v.inputUsdPerMtok;
      _model = $v.model;
      _outputUsdPerMtok = $v.outputUsdPerMtok;
      _priceRef = $v.priceRef;
      _providerId = $v.providerId;
      _reasoningInOutput = $v.reasoningInOutput;
      _structuredOutput = $v.structuredOutput;
      _uncensored = $v.uncensored;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelEntry other) {
    _$v = other as _$ModelEntry;
  }

  @override
  void update(void Function(ModelEntryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelEntry build() => _build();

  _$ModelEntry _build() {
    final _$result = _$v ??
        _$ModelEntry._(
          batchCostFactor: batchCostFactor,
          inputUsdPerMtok: inputUsdPerMtok,
          model: BuiltValueNullFieldError.checkNotNull(
              model, r'ModelEntry', 'model'),
          outputUsdPerMtok: outputUsdPerMtok,
          priceRef: priceRef,
          providerId: BuiltValueNullFieldError.checkNotNull(
              providerId, r'ModelEntry', 'providerId'),
          reasoningInOutput: reasoningInOutput,
          structuredOutput: structuredOutput,
          uncensored: uncensored,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
