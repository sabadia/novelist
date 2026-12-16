// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assertion_kind.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AssertionKind _$fact = const AssertionKind._('fact');
const AssertionKind _$belief = const AssertionKind._('belief');
const AssertionKind _$plan = const AssertionKind._('plan');
const AssertionKind _$rule = const AssertionKind._('rule');
const AssertionKind _$foreshadow = const AssertionKind._('foreshadow');

AssertionKind _$valueOf(String name) {
  switch (name) {
    case 'fact':
      return _$fact;
    case 'belief':
      return _$belief;
    case 'plan':
      return _$plan;
    case 'rule':
      return _$rule;
    case 'foreshadow':
      return _$foreshadow;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AssertionKind> _$values =
    BuiltSet<AssertionKind>(const <AssertionKind>[
  _$fact,
  _$belief,
  _$plan,
  _$rule,
  _$foreshadow,
]);

class _$AssertionKindMeta {
  const _$AssertionKindMeta();
  AssertionKind get fact => _$fact;
  AssertionKind get belief => _$belief;
  AssertionKind get plan => _$plan;
  AssertionKind get rule => _$rule;
  AssertionKind get foreshadow => _$foreshadow;
  AssertionKind valueOf(String name) => _$valueOf(name);
  BuiltSet<AssertionKind> get values => _$values;
}

abstract class _$AssertionKindMixin {
  // ignore: non_constant_identifier_names
  _$AssertionKindMeta get AssertionKind => const _$AssertionKindMeta();
}

Serializer<AssertionKind> _$assertionKindSerializer =
    _$AssertionKindSerializer();

class _$AssertionKindSerializer implements PrimitiveSerializer<AssertionKind> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'fact': 'fact',
    'belief': 'belief',
    'plan': 'plan',
    'rule': 'rule',
    'foreshadow': 'foreshadow',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'fact': 'fact',
    'belief': 'belief',
    'plan': 'plan',
    'rule': 'rule',
    'foreshadow': 'foreshadow',
  };

  @override
  final Iterable<Type> types = const <Type>[AssertionKind];
  @override
  final String wireName = 'AssertionKind';

  @override
  Object serialize(Serializers serializers, AssertionKind object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AssertionKind deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AssertionKind.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
