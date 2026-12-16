// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tier.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Tier _$premium = const Tier._('premium');
const Tier _$standard = const Tier._('standard');
const Tier _$economy = const Tier._('economy');
const Tier _$local = const Tier._('local');

Tier _$valueOf(String name) {
  switch (name) {
    case 'premium':
      return _$premium;
    case 'standard':
      return _$standard;
    case 'economy':
      return _$economy;
    case 'local':
      return _$local;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<Tier> _$values = BuiltSet<Tier>(const <Tier>[
  _$premium,
  _$standard,
  _$economy,
  _$local,
]);

class _$TierMeta {
  const _$TierMeta();
  Tier get premium => _$premium;
  Tier get standard => _$standard;
  Tier get economy => _$economy;
  Tier get local => _$local;
  Tier valueOf(String name) => _$valueOf(name);
  BuiltSet<Tier> get values => _$values;
}

abstract class _$TierMixin {
  // ignore: non_constant_identifier_names
  _$TierMeta get Tier => const _$TierMeta();
}

Serializer<Tier> _$tierSerializer = _$TierSerializer();

class _$TierSerializer implements PrimitiveSerializer<Tier> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'premium': 'premium',
    'standard': 'standard',
    'economy': 'economy',
    'local': 'local',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'premium': 'premium',
    'standard': 'standard',
    'economy': 'economy',
    'local': 'local',
  };

  @override
  final Iterable<Type> types = const <Type>[Tier];
  @override
  final String wireName = 'Tier';

  @override
  Object serialize(Serializers serializers, Tier object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Tier deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Tier.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
