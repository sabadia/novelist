//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'origin.g.dart';

/// Who put an assertion into canon.
class Origin extends EnumClass {

  @BuiltValueEnumConst(wireName: r'extracted')
  static const Origin extracted = _$extracted;
  @BuiltValueEnumConst(wireName: r'author')
  static const Origin author = _$author;

  static Serializer<Origin> get serializer => _$originSerializer;

  const Origin._(String name): super(name);

  static BuiltSet<Origin> get values => _$values;
  static Origin valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class OriginMixin = Object with _$OriginMixin;

