// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'violation_code.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ViolationCode _$continuityPeriodCharacterDead =
    const ViolationCode._('continuityPeriodCharacterDead');
const ViolationCode _$continuityPeriodCharacterAbsent =
    const ViolationCode._('continuityPeriodCharacterAbsent');
const ViolationCode _$continuityPeriodLocationMismatch =
    const ViolationCode._('continuityPeriodLocationMismatch');
const ViolationCode _$continuityPeriodInjuryContradicted =
    const ViolationCode._('continuityPeriodInjuryContradicted');
const ViolationCode _$continuityPeriodTimelineOrder =
    const ViolationCode._('continuityPeriodTimelineOrder');
const ViolationCode _$continuityPeriodKnowledgeLeak =
    const ViolationCode._('continuityPeriodKnowledgeLeak');
const ViolationCode _$continuityPeriodUnknownAssertion =
    const ViolationCode._('continuityPeriodUnknownAssertion');
const ViolationCode _$continuityPeriodCanonConflict =
    const ViolationCode._('continuityPeriodCanonConflict');

ViolationCode _$valueOf(String name) {
  switch (name) {
    case 'continuityPeriodCharacterDead':
      return _$continuityPeriodCharacterDead;
    case 'continuityPeriodCharacterAbsent':
      return _$continuityPeriodCharacterAbsent;
    case 'continuityPeriodLocationMismatch':
      return _$continuityPeriodLocationMismatch;
    case 'continuityPeriodInjuryContradicted':
      return _$continuityPeriodInjuryContradicted;
    case 'continuityPeriodTimelineOrder':
      return _$continuityPeriodTimelineOrder;
    case 'continuityPeriodKnowledgeLeak':
      return _$continuityPeriodKnowledgeLeak;
    case 'continuityPeriodUnknownAssertion':
      return _$continuityPeriodUnknownAssertion;
    case 'continuityPeriodCanonConflict':
      return _$continuityPeriodCanonConflict;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ViolationCode> _$values =
    BuiltSet<ViolationCode>(const <ViolationCode>[
  _$continuityPeriodCharacterDead,
  _$continuityPeriodCharacterAbsent,
  _$continuityPeriodLocationMismatch,
  _$continuityPeriodInjuryContradicted,
  _$continuityPeriodTimelineOrder,
  _$continuityPeriodKnowledgeLeak,
  _$continuityPeriodUnknownAssertion,
  _$continuityPeriodCanonConflict,
]);

class _$ViolationCodeMeta {
  const _$ViolationCodeMeta();
  ViolationCode get continuityPeriodCharacterDead =>
      _$continuityPeriodCharacterDead;
  ViolationCode get continuityPeriodCharacterAbsent =>
      _$continuityPeriodCharacterAbsent;
  ViolationCode get continuityPeriodLocationMismatch =>
      _$continuityPeriodLocationMismatch;
  ViolationCode get continuityPeriodInjuryContradicted =>
      _$continuityPeriodInjuryContradicted;
  ViolationCode get continuityPeriodTimelineOrder =>
      _$continuityPeriodTimelineOrder;
  ViolationCode get continuityPeriodKnowledgeLeak =>
      _$continuityPeriodKnowledgeLeak;
  ViolationCode get continuityPeriodUnknownAssertion =>
      _$continuityPeriodUnknownAssertion;
  ViolationCode get continuityPeriodCanonConflict =>
      _$continuityPeriodCanonConflict;
  ViolationCode valueOf(String name) => _$valueOf(name);
  BuiltSet<ViolationCode> get values => _$values;
}

abstract class _$ViolationCodeMixin {
  // ignore: non_constant_identifier_names
  _$ViolationCodeMeta get ViolationCode => const _$ViolationCodeMeta();
}

Serializer<ViolationCode> _$violationCodeSerializer =
    _$ViolationCodeSerializer();

class _$ViolationCodeSerializer implements PrimitiveSerializer<ViolationCode> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'continuityPeriodCharacterDead': 'continuity.character_dead',
    'continuityPeriodCharacterAbsent': 'continuity.character_absent',
    'continuityPeriodLocationMismatch': 'continuity.location_mismatch',
    'continuityPeriodInjuryContradicted': 'continuity.injury_contradicted',
    'continuityPeriodTimelineOrder': 'continuity.timeline_order',
    'continuityPeriodKnowledgeLeak': 'continuity.knowledge_leak',
    'continuityPeriodUnknownAssertion': 'continuity.unknown_assertion',
    'continuityPeriodCanonConflict': 'continuity.canon_conflict',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'continuity.character_dead': 'continuityPeriodCharacterDead',
    'continuity.character_absent': 'continuityPeriodCharacterAbsent',
    'continuity.location_mismatch': 'continuityPeriodLocationMismatch',
    'continuity.injury_contradicted': 'continuityPeriodInjuryContradicted',
    'continuity.timeline_order': 'continuityPeriodTimelineOrder',
    'continuity.knowledge_leak': 'continuityPeriodKnowledgeLeak',
    'continuity.unknown_assertion': 'continuityPeriodUnknownAssertion',
    'continuity.canon_conflict': 'continuityPeriodCanonConflict',
  };

  @override
  final Iterable<Type> types = const <Type>[ViolationCode];
  @override
  final String wireName = 'ViolationCode';

  @override
  Object serialize(Serializers serializers, ViolationCode object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ViolationCode deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ViolationCode.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
