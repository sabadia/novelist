//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'dialect.g.dart';

class Dialect extends EnumClass {

  @BuiltValueEnumConst(wireName: r'en')
  static const Dialect en = _$en;
  @BuiltValueEnumConst(wireName: r'bn_bd')
  static const Dialect bnBd = _$bnBd;
  @BuiltValueEnumConst(wireName: r'bn_kolkata')
  static const Dialect bnKolkata = _$bnKolkata;

  static Serializer<Dialect> get serializer => _$dialectSerializer;

  const Dialect._(String name): super(name);

  static BuiltSet<Dialect> get values => _$values;
  static Dialect valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class DialectMixin = Object with _$DialectMixin;

