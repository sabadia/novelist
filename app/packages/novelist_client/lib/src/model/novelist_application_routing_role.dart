//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'novelist_application_routing_role.g.dart';

class NovelistApplicationRoutingRole extends EnumClass {

  @BuiltValueEnumConst(wireName: r'architect')
  static const NovelistApplicationRoutingRole architect = _$architect;
  @BuiltValueEnumConst(wireName: r'outliner')
  static const NovelistApplicationRoutingRole outliner = _$outliner;
  @BuiltValueEnumConst(wireName: r'planner')
  static const NovelistApplicationRoutingRole planner = _$planner;
  @BuiltValueEnumConst(wireName: r'novelist')
  static const NovelistApplicationRoutingRole novelist = _$novelist;
  @BuiltValueEnumConst(wireName: r'extractor')
  static const NovelistApplicationRoutingRole extractor = _$extractor;
  @BuiltValueEnumConst(wireName: r'validator')
  static const NovelistApplicationRoutingRole validator = _$validator;
  @BuiltValueEnumConst(wireName: r'impact_checker')
  static const NovelistApplicationRoutingRole impactChecker = _$impactChecker;
  @BuiltValueEnumConst(wireName: r'summarizer')
  static const NovelistApplicationRoutingRole summarizer = _$summarizer;
  @BuiltValueEnumConst(wireName: r'editor')
  static const NovelistApplicationRoutingRole editor = _$editor;

  static Serializer<NovelistApplicationRoutingRole> get serializer => _$novelistApplicationRoutingRoleSerializer;

  const NovelistApplicationRoutingRole._(String name): super(name);

  static BuiltSet<NovelistApplicationRoutingRole> get values => _$values;
  static NovelistApplicationRoutingRole valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class NovelistApplicationRoutingRoleMixin = Object with _$NovelistApplicationRoutingRoleMixin;

