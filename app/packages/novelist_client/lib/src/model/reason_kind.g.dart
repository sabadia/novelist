// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reason_kind.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ReasonKind _$changedFact = const ReasonKind._('changedFact');
const ReasonKind _$mentionsEntity = const ReasonKind._('mentionsEntity');

ReasonKind _$valueOf(String name) {
  switch (name) {
    case 'changedFact':
      return _$changedFact;
    case 'mentionsEntity':
      return _$mentionsEntity;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ReasonKind> _$values = BuiltSet<ReasonKind>(const <ReasonKind>[
  _$changedFact,
  _$mentionsEntity,
]);

class _$ReasonKindMeta {
  const _$ReasonKindMeta();
  ReasonKind get changedFact => _$changedFact;
  ReasonKind get mentionsEntity => _$mentionsEntity;
  ReasonKind valueOf(String name) => _$valueOf(name);
  BuiltSet<ReasonKind> get values => _$values;
}

abstract class _$ReasonKindMixin {
  // ignore: non_constant_identifier_names
  _$ReasonKindMeta get ReasonKind => const _$ReasonKindMeta();
}

Serializer<ReasonKind> _$reasonKindSerializer = _$ReasonKindSerializer();

class _$ReasonKindSerializer implements PrimitiveSerializer<ReasonKind> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'changedFact': 'changed_fact',
    'mentionsEntity': 'mentions_entity',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'changed_fact': 'changedFact',
    'mentions_entity': 'mentionsEntity',
  };

  @override
  final Iterable<Type> types = const <Type>[ReasonKind];
  @override
  final String wireName = 'ReasonKind';

  @override
  Object serialize(Serializers serializers, ReasonKind object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ReasonKind deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ReasonKind.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
