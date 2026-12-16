//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'assertion_status.g.dart';

/// Whether an assertion may still be relied on.
class AssertionStatus extends EnumClass {

  @BuiltValueEnumConst(wireName: r'active')
  static const AssertionStatus active = _$active;
  @BuiltValueEnumConst(wireName: r'stale')
  static const AssertionStatus stale = _$stale;
  @BuiltValueEnumConst(wireName: r'retracted')
  static const AssertionStatus retracted = _$retracted;

  static Serializer<AssertionStatus> get serializer => _$assertionStatusSerializer;

  const AssertionStatus._(String name): super(name);

  static BuiltSet<AssertionStatus> get values => _$values;
  static AssertionStatus valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class AssertionStatusMixin = Object with _$AssertionStatusMixin;

