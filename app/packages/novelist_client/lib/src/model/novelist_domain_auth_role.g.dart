// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'novelist_domain_auth_role.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const NovelistDomainAuthRole _$viewer =
    const NovelistDomainAuthRole._('viewer');
const NovelistDomainAuthRole _$editor =
    const NovelistDomainAuthRole._('editor');
const NovelistDomainAuthRole _$owner = const NovelistDomainAuthRole._('owner');

NovelistDomainAuthRole _$valueOf(String name) {
  switch (name) {
    case 'viewer':
      return _$viewer;
    case 'editor':
      return _$editor;
    case 'owner':
      return _$owner;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<NovelistDomainAuthRole> _$values =
    BuiltSet<NovelistDomainAuthRole>(const <NovelistDomainAuthRole>[
  _$viewer,
  _$editor,
  _$owner,
]);

class _$NovelistDomainAuthRoleMeta {
  const _$NovelistDomainAuthRoleMeta();
  NovelistDomainAuthRole get viewer => _$viewer;
  NovelistDomainAuthRole get editor => _$editor;
  NovelistDomainAuthRole get owner => _$owner;
  NovelistDomainAuthRole valueOf(String name) => _$valueOf(name);
  BuiltSet<NovelistDomainAuthRole> get values => _$values;
}

abstract class _$NovelistDomainAuthRoleMixin {
  // ignore: non_constant_identifier_names
  _$NovelistDomainAuthRoleMeta get NovelistDomainAuthRole =>
      const _$NovelistDomainAuthRoleMeta();
}

Serializer<NovelistDomainAuthRole> _$novelistDomainAuthRoleSerializer =
    _$NovelistDomainAuthRoleSerializer();

class _$NovelistDomainAuthRoleSerializer
    implements PrimitiveSerializer<NovelistDomainAuthRole> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'viewer': 'viewer',
    'editor': 'editor',
    'owner': 'owner',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'viewer': 'viewer',
    'editor': 'editor',
    'owner': 'owner',
  };

  @override
  final Iterable<Type> types = const <Type>[NovelistDomainAuthRole];
  @override
  final String wireName = 'NovelistDomainAuthRole';

  @override
  Object serialize(Serializers serializers, NovelistDomainAuthRole object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  NovelistDomainAuthRole deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      NovelistDomainAuthRole.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
