//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'form.g.dart';

class Form extends EnumClass {

  @BuiltValueEnumConst(wireName: r'novel')
  static const Form novel = _$novel;
  @BuiltValueEnumConst(wireName: r'serial')
  static const Form serial = _$serial;
  @BuiltValueEnumConst(wireName: r'one_shot')
  static const Form oneShot = _$oneShot;

  static Serializer<Form> get serializer => _$formSerializer;

  const Form._(String name): super(name);

  static BuiltSet<Form> get values => _$values;
  static Form valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class FormMixin = Object with _$FormMixin;

