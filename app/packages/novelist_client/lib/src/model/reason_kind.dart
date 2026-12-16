//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reason_kind.g.dart';

class ReasonKind extends EnumClass {

  @BuiltValueEnumConst(wireName: r'changed_fact')
  static const ReasonKind changedFact = _$changedFact;
  @BuiltValueEnumConst(wireName: r'mentions_entity')
  static const ReasonKind mentionsEntity = _$mentionsEntity;

  static Serializer<ReasonKind> get serializer => _$reasonKindSerializer;

  const ReasonKind._(String name): super(name);

  static BuiltSet<ReasonKind> get values => _$values;
  static ReasonKind valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ReasonKindMixin = Object with _$ReasonKindMixin;

