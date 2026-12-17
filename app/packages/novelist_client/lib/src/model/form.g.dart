// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'form.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const Form _$novel = const Form._('novel');
const Form _$serial = const Form._('serial');
const Form _$oneShot = const Form._('oneShot');

Form _$valueOf(String name) {
  switch (name) {
    case 'novel':
      return _$novel;
    case 'serial':
      return _$serial;
    case 'oneShot':
      return _$oneShot;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<Form> _$values = BuiltSet<Form>(const <Form>[
  _$novel,
  _$serial,
  _$oneShot,
]);

class _$FormMeta {
  const _$FormMeta();
  Form get novel => _$novel;
  Form get serial => _$serial;
  Form get oneShot => _$oneShot;
  Form valueOf(String name) => _$valueOf(name);
  BuiltSet<Form> get values => _$values;
}

abstract class _$FormMixin {
  // ignore: non_constant_identifier_names
  _$FormMeta get Form => const _$FormMeta();
}

Serializer<Form> _$formSerializer = _$FormSerializer();

class _$FormSerializer implements PrimitiveSerializer<Form> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'novel': 'novel',
    'serial': 'serial',
    'oneShot': 'one_shot',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'novel': 'novel',
    'serial': 'serial',
    'one_shot': 'oneShot',
  };

  @override
  final Iterable<Type> types = const <Type>[Form];
  @override
  final String wireName = 'Form';

  @override
  Object serialize(Serializers serializers, Form object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  Form deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      Form.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
