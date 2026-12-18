//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'violation_code.g.dart';

/// Stable identifiers for the checks. These are part of the public contract.
class ViolationCode extends EnumClass {

  @BuiltValueEnumConst(wireName: r'continuity.character_dead')
  static const ViolationCode continuityPeriodCharacterDead = _$continuityPeriodCharacterDead;
  @BuiltValueEnumConst(wireName: r'continuity.character_absent')
  static const ViolationCode continuityPeriodCharacterAbsent = _$continuityPeriodCharacterAbsent;
  @BuiltValueEnumConst(wireName: r'continuity.location_mismatch')
  static const ViolationCode continuityPeriodLocationMismatch = _$continuityPeriodLocationMismatch;
  @BuiltValueEnumConst(wireName: r'continuity.injury_contradicted')
  static const ViolationCode continuityPeriodInjuryContradicted = _$continuityPeriodInjuryContradicted;
  @BuiltValueEnumConst(wireName: r'continuity.timeline_order')
  static const ViolationCode continuityPeriodTimelineOrder = _$continuityPeriodTimelineOrder;
  @BuiltValueEnumConst(wireName: r'continuity.knowledge_leak')
  static const ViolationCode continuityPeriodKnowledgeLeak = _$continuityPeriodKnowledgeLeak;
  @BuiltValueEnumConst(wireName: r'continuity.unknown_assertion')
  static const ViolationCode continuityPeriodUnknownAssertion = _$continuityPeriodUnknownAssertion;
  @BuiltValueEnumConst(wireName: r'continuity.canon_conflict')
  static const ViolationCode continuityPeriodCanonConflict = _$continuityPeriodCanonConflict;

  static Serializer<ViolationCode> get serializer => _$violationCodeSerializer;

  const ViolationCode._(String name): super(name);

  static BuiltSet<ViolationCode> get values => _$values;
  static ViolationCode valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ViolationCodeMixin = Object with _$ViolationCodeMixin;

