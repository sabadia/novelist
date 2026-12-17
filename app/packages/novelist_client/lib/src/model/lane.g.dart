// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lane.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Lane _$household = const Lane._('household');
const Lane _$stepFamily = const Lane._('stepFamily');
const Lane _$bloodRelation = const Lane._('bloodRelation');
const Lane _$nonConsent = const Lane._('nonConsent');
const Lane _$powerPlay = const Lane._('powerPlay');
const Lane _$group = const Lane._('group');
const Lane _$swap = const Lane._('swap');
const Lane _$exhibition = const Lane._('exhibition');

Lane _$valueOf(String name) {
  switch (name) {
    case 'household':
      return _$household;
    case 'stepFamily':
      return _$stepFamily;
    case 'bloodRelation':
      return _$bloodRelation;
    case 'nonConsent':
      return _$nonConsent;
    case 'powerPlay':
      return _$powerPlay;
    case 'group':
      return _$group;
    case 'swap':
      return _$swap;
    case 'exhibition':
      return _$exhibition;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<Lane> _$values = BuiltSet<Lane>(const <Lane>[
  _$household,
  _$stepFamily,
  _$bloodRelation,
  _$nonConsent,
  _$powerPlay,
  _$group,
  _$swap,
  _$exhibition,
]);

class _$LaneMeta {
  const _$LaneMeta();
  Lane get household => _$household;
  Lane get stepFamily => _$stepFamily;
  Lane get bloodRelation => _$bloodRelation;
  Lane get nonConsent => _$nonConsent;
  Lane get powerPlay => _$powerPlay;
  Lane get group => _$group;
  Lane get swap => _$swap;
  Lane get exhibition => _$exhibition;
  Lane valueOf(String name) => _$valueOf(name);
  BuiltSet<Lane> get values => _$values;
}

abstract class _$LaneMixin {
  // ignore: non_constant_identifier_names
  _$LaneMeta get Lane => const _$LaneMeta();
}

Serializer<Lane> _$laneSerializer = _$LaneSerializer();

class _$LaneSerializer implements PrimitiveSerializer<Lane> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'household': 'household',
    'stepFamily': 'step_family',
    'bloodRelation': 'blood_relation',
    'nonConsent': 'non_consent',
    'powerPlay': 'power_play',
    'group': 'group',
    'swap': 'swap',
    'exhibition': 'exhibition',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'household': 'household',
    'step_family': 'stepFamily',
    'blood_relation': 'bloodRelation',
    'non_consent': 'nonConsent',
    'power_play': 'powerPlay',
    'group': 'group',
    'swap': 'swap',
    'exhibition': 'exhibition',
  };

  @override
  final Iterable<Type> types = const <Type>[Lane];
  @override
  final String wireName = 'Lane';

  @override
  Object serialize(Serializers serializers, Lane object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Lane deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Lane.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
