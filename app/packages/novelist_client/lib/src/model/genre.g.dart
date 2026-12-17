// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'genre.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Genre _$literary = const Genre._('literary');
const Genre _$erotica = const Genre._('erotica');

Genre _$valueOf(String name) {
  switch (name) {
    case 'literary':
      return _$literary;
    case 'erotica':
      return _$erotica;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<Genre> _$values = BuiltSet<Genre>(const <Genre>[
  _$literary,
  _$erotica,
]);

class _$GenreMeta {
  const _$GenreMeta();
  Genre get literary => _$literary;
  Genre get erotica => _$erotica;
  Genre valueOf(String name) => _$valueOf(name);
  BuiltSet<Genre> get values => _$values;
}

abstract class _$GenreMixin {
  // ignore: non_constant_identifier_names
  _$GenreMeta get Genre => const _$GenreMeta();
}

Serializer<Genre> _$genreSerializer = _$GenreSerializer();

class _$GenreSerializer implements PrimitiveSerializer<Genre> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'literary': 'literary',
    'erotica': 'erotica',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'literary': 'literary',
    'erotica': 'erotica',
  };

  @override
  final Iterable<Type> types = const <Type>[Genre];
  @override
  final String wireName = 'Genre';

  @override
  Object serialize(Serializers serializers, Genre object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Genre deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Genre.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
