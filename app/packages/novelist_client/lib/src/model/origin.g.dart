// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'origin.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Origin _$extracted = const Origin._('extracted');
const Origin _$author = const Origin._('author');

Origin _$valueOf(String name) {
  switch (name) {
    case 'extracted':
      return _$extracted;
    case 'author':
      return _$author;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<Origin> _$values = BuiltSet<Origin>(const <Origin>[
  _$extracted,
  _$author,
]);

class _$OriginMeta {
  const _$OriginMeta();
  Origin get extracted => _$extracted;
  Origin get author => _$author;
  Origin valueOf(String name) => _$valueOf(name);
  BuiltSet<Origin> get values => _$values;
}

abstract class _$OriginMixin {
  // ignore: non_constant_identifier_names
  _$OriginMeta get Origin => const _$OriginMeta();
}

Serializer<Origin> _$originSerializer = _$OriginSerializer();

class _$OriginSerializer implements PrimitiveSerializer<Origin> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'extracted': 'extracted',
    'author': 'author',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'extracted': 'extracted',
    'author': 'author',
  };

  @override
  final Iterable<Type> types = const <Type>[Origin];
  @override
  final String wireName = 'Origin';

  @override
  Object serialize(Serializers serializers, Origin object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Origin deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Origin.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
