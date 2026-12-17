//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'lane.g.dart';

/// A kind of adult theme an author can opt into. Every lane is off unless chosen, and choosing one allows it without requiring it. The same rule applies to all lanes.
class Lane extends EnumClass {

  @BuiltValueEnumConst(wireName: r'household')
  static const Lane household = _$household;
  @BuiltValueEnumConst(wireName: r'step_family')
  static const Lane stepFamily = _$stepFamily;
  @BuiltValueEnumConst(wireName: r'blood_relation')
  static const Lane bloodRelation = _$bloodRelation;
  @BuiltValueEnumConst(wireName: r'non_consent')
  static const Lane nonConsent = _$nonConsent;
  @BuiltValueEnumConst(wireName: r'power_play')
  static const Lane powerPlay = _$powerPlay;
  @BuiltValueEnumConst(wireName: r'group')
  static const Lane group = _$group;
  @BuiltValueEnumConst(wireName: r'swap')
  static const Lane swap = _$swap;
  @BuiltValueEnumConst(wireName: r'exhibition')
  static const Lane exhibition = _$exhibition;

  static Serializer<Lane> get serializer => _$laneSerializer;

  const Lane._(String name): super(name);

  static BuiltSet<Lane> get values => _$values;
  static Lane valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class LaneMixin = Object with _$LaneMixin;

