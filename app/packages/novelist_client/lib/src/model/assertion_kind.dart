//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'assertion_kind.g.dart';

/// What sort of claim an assertion is.
class AssertionKind extends EnumClass {

  @BuiltValueEnumConst(wireName: r'fact')
  static const AssertionKind fact = _$fact;
  @BuiltValueEnumConst(wireName: r'belief')
  static const AssertionKind belief = _$belief;
  @BuiltValueEnumConst(wireName: r'plan')
  static const AssertionKind plan = _$plan;
  @BuiltValueEnumConst(wireName: r'rule')
  static const AssertionKind rule = _$rule;
  @BuiltValueEnumConst(wireName: r'foreshadow')
  static const AssertionKind foreshadow = _$foreshadow;

  static Serializer<AssertionKind> get serializer => _$assertionKindSerializer;

  const AssertionKind._(String name): super(name);

  static BuiltSet<AssertionKind> get values => _$values;
  static AssertionKind valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class AssertionKindMixin = Object with _$AssertionKindMixin;

