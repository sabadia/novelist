// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dialect.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Dialect _$en = const Dialect._('en');
const Dialect _$bnBd = const Dialect._('bnBd');
const Dialect _$bnKolkata = const Dialect._('bnKolkata');

Dialect _$valueOf(String name) {
  switch (name) {
    case 'en':
      return _$en;
    case 'bnBd':
      return _$bnBd;
    case 'bnKolkata':
      return _$bnKolkata;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<Dialect> _$values = BuiltSet<Dialect>(const <Dialect>[
  _$en,
  _$bnBd,
  _$bnKolkata,
]);

class _$DialectMeta {
  const _$DialectMeta();
  Dialect get en => _$en;
  Dialect get bnBd => _$bnBd;
  Dialect get bnKolkata => _$bnKolkata;
  Dialect valueOf(String name) => _$valueOf(name);
  BuiltSet<Dialect> get values => _$values;
}

abstract class _$DialectMixin {
  // ignore: non_constant_identifier_names
  _$DialectMeta get Dialect => const _$DialectMeta();
}

Serializer<Dialect> _$dialectSerializer = _$DialectSerializer();

class _$DialectSerializer implements PrimitiveSerializer<Dialect> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'en': 'en',
    'bnBd': 'bn_bd',
    'bnKolkata': 'bn_kolkata',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'en': 'en',
    'bn_bd': 'bnBd',
    'bn_kolkata': 'bnKolkata',
  };

  @override
  final Iterable<Type> types = const <Type>[Dialect];
  @override
  final String wireName = 'Dialect';

  @override
  Object serialize(Serializers serializers, Dialect object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Dialect deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Dialect.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
