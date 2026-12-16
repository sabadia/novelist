// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assertion_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AssertionStatus _$active = const AssertionStatus._('active');
const AssertionStatus _$stale = const AssertionStatus._('stale');
const AssertionStatus _$retracted = const AssertionStatus._('retracted');

AssertionStatus _$valueOf(String name) {
  switch (name) {
    case 'active':
      return _$active;
    case 'stale':
      return _$stale;
    case 'retracted':
      return _$retracted;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AssertionStatus> _$values =
    BuiltSet<AssertionStatus>(const <AssertionStatus>[
  _$active,
  _$stale,
  _$retracted,
]);

class _$AssertionStatusMeta {
  const _$AssertionStatusMeta();
  AssertionStatus get active => _$active;
  AssertionStatus get stale => _$stale;
  AssertionStatus get retracted => _$retracted;
  AssertionStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<AssertionStatus> get values => _$values;
}

abstract class _$AssertionStatusMixin {
  // ignore: non_constant_identifier_names
  _$AssertionStatusMeta get AssertionStatus => const _$AssertionStatusMeta();
}

Serializer<AssertionStatus> _$assertionStatusSerializer =
    _$AssertionStatusSerializer();

class _$AssertionStatusSerializer
    implements PrimitiveSerializer<AssertionStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'active': 'active',
    'stale': 'stale',
    'retracted': 'retracted',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'active': 'active',
    'stale': 'stale',
    'retracted': 'retracted',
  };

  @override
  final Iterable<Type> types = const <Type>[AssertionStatus];
  @override
  final String wireName = 'AssertionStatus';

  @override
  Object serialize(Serializers serializers, AssertionStatus object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AssertionStatus deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AssertionStatus.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
