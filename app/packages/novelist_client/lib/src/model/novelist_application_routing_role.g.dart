// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'novelist_application_routing_role.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const NovelistApplicationRoutingRole _$architect =
    const NovelistApplicationRoutingRole._('architect');
const NovelistApplicationRoutingRole _$outliner =
    const NovelistApplicationRoutingRole._('outliner');
const NovelistApplicationRoutingRole _$planner =
    const NovelistApplicationRoutingRole._('planner');
const NovelistApplicationRoutingRole _$novelist =
    const NovelistApplicationRoutingRole._('novelist');
const NovelistApplicationRoutingRole _$extractor =
    const NovelistApplicationRoutingRole._('extractor');
const NovelistApplicationRoutingRole _$validator =
    const NovelistApplicationRoutingRole._('validator');
const NovelistApplicationRoutingRole _$impactChecker =
    const NovelistApplicationRoutingRole._('impactChecker');
const NovelistApplicationRoutingRole _$summarizer =
    const NovelistApplicationRoutingRole._('summarizer');
const NovelistApplicationRoutingRole _$editor =
    const NovelistApplicationRoutingRole._('editor');

NovelistApplicationRoutingRole _$valueOf(String name) {
  switch (name) {
    case 'architect':
      return _$architect;
    case 'outliner':
      return _$outliner;
    case 'planner':
      return _$planner;
    case 'novelist':
      return _$novelist;
    case 'extractor':
      return _$extractor;
    case 'validator':
      return _$validator;
    case 'impactChecker':
      return _$impactChecker;
    case 'summarizer':
      return _$summarizer;
    case 'editor':
      return _$editor;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<NovelistApplicationRoutingRole> _$values = BuiltSet<
    NovelistApplicationRoutingRole>(const <NovelistApplicationRoutingRole>[
  _$architect,
  _$outliner,
  _$planner,
  _$novelist,
  _$extractor,
  _$validator,
  _$impactChecker,
  _$summarizer,
  _$editor,
]);

class _$NovelistApplicationRoutingRoleMeta {
  const _$NovelistApplicationRoutingRoleMeta();
  NovelistApplicationRoutingRole get architect => _$architect;
  NovelistApplicationRoutingRole get outliner => _$outliner;
  NovelistApplicationRoutingRole get planner => _$planner;
  NovelistApplicationRoutingRole get novelist => _$novelist;
  NovelistApplicationRoutingRole get extractor => _$extractor;
  NovelistApplicationRoutingRole get validator => _$validator;
  NovelistApplicationRoutingRole get impactChecker => _$impactChecker;
  NovelistApplicationRoutingRole get summarizer => _$summarizer;
  NovelistApplicationRoutingRole get editor => _$editor;
  NovelistApplicationRoutingRole valueOf(String name) => _$valueOf(name);
  BuiltSet<NovelistApplicationRoutingRole> get values => _$values;
}

abstract class _$NovelistApplicationRoutingRoleMixin {
  // ignore: non_constant_identifier_names
  _$NovelistApplicationRoutingRoleMeta get NovelistApplicationRoutingRole =>
      const _$NovelistApplicationRoutingRoleMeta();
}

Serializer<NovelistApplicationRoutingRole>
    _$novelistApplicationRoutingRoleSerializer =
    _$NovelistApplicationRoutingRoleSerializer();

class _$NovelistApplicationRoutingRoleSerializer
    implements PrimitiveSerializer<NovelistApplicationRoutingRole> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'architect': 'architect',
    'outliner': 'outliner',
    'planner': 'planner',
    'novelist': 'novelist',
    'extractor': 'extractor',
    'validator': 'validator',
    'impactChecker': 'impact_checker',
    'summarizer': 'summarizer',
    'editor': 'editor',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'architect': 'architect',
    'outliner': 'outliner',
    'planner': 'planner',
    'novelist': 'novelist',
    'extractor': 'extractor',
    'validator': 'validator',
    'impact_checker': 'impactChecker',
    'summarizer': 'summarizer',
    'editor': 'editor',
  };

  @override
  final Iterable<Type> types = const <Type>[NovelistApplicationRoutingRole];
  @override
  final String wireName = 'NovelistApplicationRoutingRole';

  @override
  Object serialize(
          Serializers serializers, NovelistApplicationRoutingRole object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  NovelistApplicationRoutingRole deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      NovelistApplicationRoutingRole.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
