// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dialogue_format.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DialogueFormat _$quoted = const DialogueFormat._('quoted');
const DialogueFormat _$script = const DialogueFormat._('script');

DialogueFormat _$valueOf(String name) {
  switch (name) {
    case 'quoted':
      return _$quoted;
    case 'script':
      return _$script;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DialogueFormat> _$values =
    BuiltSet<DialogueFormat>(const <DialogueFormat>[
  _$quoted,
  _$script,
]);

class _$DialogueFormatMeta {
  const _$DialogueFormatMeta();
  DialogueFormat get quoted => _$quoted;
  DialogueFormat get script => _$script;
  DialogueFormat valueOf(String name) => _$valueOf(name);
  BuiltSet<DialogueFormat> get values => _$values;
}

abstract class _$DialogueFormatMixin {
  // ignore: non_constant_identifier_names
  _$DialogueFormatMeta get DialogueFormat => const _$DialogueFormatMeta();
}

Serializer<DialogueFormat> _$dialogueFormatSerializer =
    _$DialogueFormatSerializer();

class _$DialogueFormatSerializer
    implements PrimitiveSerializer<DialogueFormat> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'quoted': 'quoted',
    'script': 'script',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'quoted': 'quoted',
    'script': 'script',
  };

  @override
  final Iterable<Type> types = const <Type>[DialogueFormat];
  @override
  final String wireName = 'DialogueFormat';

  @override
  Object serialize(Serializers serializers, DialogueFormat object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  DialogueFormat deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      DialogueFormat.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
