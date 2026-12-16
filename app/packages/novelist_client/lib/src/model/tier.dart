//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'tier.g.dart';

class Tier extends EnumClass {

  @BuiltValueEnumConst(wireName: r'premium')
  static const Tier premium = _$premium;
  @BuiltValueEnumConst(wireName: r'standard')
  static const Tier standard = _$standard;
  @BuiltValueEnumConst(wireName: r'economy')
  static const Tier economy = _$economy;
  @BuiltValueEnumConst(wireName: r'local')
  static const Tier local = _$local;

  static Serializer<Tier> get serializer => _$tierSerializer;

  const Tier._(String name): super(name);

  static BuiltSet<Tier> get values => _$values;
  static Tier valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class TierMixin = Object with _$TierMixin;

