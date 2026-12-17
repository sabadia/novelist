// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Rating _$general = const Rating._('general');
const Rating _$mature = const Rating._('mature');
const Rating _$explicit = const Rating._('explicit');

Rating _$valueOf(String name) {
  switch (name) {
    case 'general':
      return _$general;
    case 'mature':
      return _$mature;
    case 'explicit':
      return _$explicit;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<Rating> _$values = BuiltSet<Rating>(const <Rating>[
  _$general,
  _$mature,
  _$explicit,
]);

class _$RatingMeta {
  const _$RatingMeta();
  Rating get general => _$general;
  Rating get mature => _$mature;
  Rating get explicit => _$explicit;
  Rating valueOf(String name) => _$valueOf(name);
  BuiltSet<Rating> get values => _$values;
}

abstract class _$RatingMixin {
  // ignore: non_constant_identifier_names
  _$RatingMeta get Rating => const _$RatingMeta();
}

Serializer<Rating> _$ratingSerializer = _$RatingSerializer();

class _$RatingSerializer implements PrimitiveSerializer<Rating> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'general': 'general',
    'mature': 'mature',
    'explicit': 'explicit',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'general': 'general',
    'mature': 'mature',
    'explicit': 'explicit',
  };

  @override
  final Iterable<Type> types = const <Type>[Rating];
  @override
  final String wireName = 'Rating';

  @override
  Object serialize(Serializers serializers, Rating object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Rating deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Rating.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
