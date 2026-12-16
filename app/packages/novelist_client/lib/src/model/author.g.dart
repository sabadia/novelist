// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'author.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Author _$model = const Author._('model');
const Author _$human = const Author._('human');

Author _$valueOf(String name) {
  switch (name) {
    case 'model':
      return _$model;
    case 'human':
      return _$human;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<Author> _$values = BuiltSet<Author>(const <Author>[
  _$model,
  _$human,
]);

class _$AuthorMeta {
  const _$AuthorMeta();
  Author get model => _$model;
  Author get human => _$human;
  Author valueOf(String name) => _$valueOf(name);
  BuiltSet<Author> get values => _$values;
}

abstract class _$AuthorMixin {
  // ignore: non_constant_identifier_names
  _$AuthorMeta get Author => const _$AuthorMeta();
}

Serializer<Author> _$authorSerializer = _$AuthorSerializer();

class _$AuthorSerializer implements PrimitiveSerializer<Author> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'model': 'model',
    'human': 'human',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'model': 'model',
    'human': 'human',
  };

  @override
  final Iterable<Type> types = const <Type>[Author];
  @override
  final String wireName = 'Author';

  @override
  Object serialize(Serializers serializers, Author object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Author deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Author.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
