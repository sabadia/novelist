// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_kind.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ProviderKind _$anthropic = const ProviderKind._('anthropic');
const ProviderKind _$gemini = const ProviderKind._('gemini');
const ProviderKind _$openaiCompatible =
    const ProviderKind._('openaiCompatible');
const ProviderKind _$ollama = const ProviderKind._('ollama');

ProviderKind _$valueOf(String name) {
  switch (name) {
    case 'anthropic':
      return _$anthropic;
    case 'gemini':
      return _$gemini;
    case 'openaiCompatible':
      return _$openaiCompatible;
    case 'ollama':
      return _$ollama;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ProviderKind> _$values =
    BuiltSet<ProviderKind>(const <ProviderKind>[
  _$anthropic,
  _$gemini,
  _$openaiCompatible,
  _$ollama,
]);

class _$ProviderKindMeta {
  const _$ProviderKindMeta();
  ProviderKind get anthropic => _$anthropic;
  ProviderKind get gemini => _$gemini;
  ProviderKind get openaiCompatible => _$openaiCompatible;
  ProviderKind get ollama => _$ollama;
  ProviderKind valueOf(String name) => _$valueOf(name);
  BuiltSet<ProviderKind> get values => _$values;
}

abstract class _$ProviderKindMixin {
  // ignore: non_constant_identifier_names
  _$ProviderKindMeta get ProviderKind => const _$ProviderKindMeta();
}

Serializer<ProviderKind> _$providerKindSerializer = _$ProviderKindSerializer();

class _$ProviderKindSerializer implements PrimitiveSerializer<ProviderKind> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'anthropic': 'anthropic',
    'gemini': 'gemini',
    'openaiCompatible': 'openai-compatible',
    'ollama': 'ollama',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'anthropic': 'anthropic',
    'gemini': 'gemini',
    'openai-compatible': 'openaiCompatible',
    'ollama': 'ollama',
  };

  @override
  final Iterable<Type> types = const <Type>[ProviderKind];
  @override
  final String wireName = 'ProviderKind';

  @override
  Object serialize(Serializers serializers, ProviderKind object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ProviderKind deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ProviderKind.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
