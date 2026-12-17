//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'genre.g.dart';

class Genre extends EnumClass {

  @BuiltValueEnumConst(wireName: r'literary')
  static const Genre literary = _$literary;
  @BuiltValueEnumConst(wireName: r'erotica')
  static const Genre erotica = _$erotica;

  static Serializer<Genre> get serializer => _$genreSerializer;

  const Genre._(String name): super(name);

  static BuiltSet<Genre> get values => _$values;
  static Genre valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class GenreMixin = Object with _$GenreMixin;

