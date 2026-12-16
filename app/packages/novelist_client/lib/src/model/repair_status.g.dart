// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repair_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RepairStatus _$proposed = const RepairStatus._('proposed');
const RepairStatus _$approved = const RepairStatus._('approved');
const RepairStatus _$rejected = const RepairStatus._('rejected');
const RepairStatus _$superseded = const RepairStatus._('superseded');

RepairStatus _$valueOf(String name) {
  switch (name) {
    case 'proposed':
      return _$proposed;
    case 'approved':
      return _$approved;
    case 'rejected':
      return _$rejected;
    case 'superseded':
      return _$superseded;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RepairStatus> _$values =
    BuiltSet<RepairStatus>(const <RepairStatus>[
  _$proposed,
  _$approved,
  _$rejected,
  _$superseded,
]);

class _$RepairStatusMeta {
  const _$RepairStatusMeta();
  RepairStatus get proposed => _$proposed;
  RepairStatus get approved => _$approved;
  RepairStatus get rejected => _$rejected;
  RepairStatus get superseded => _$superseded;
  RepairStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<RepairStatus> get values => _$values;
}

abstract class _$RepairStatusMixin {
  // ignore: non_constant_identifier_names
  _$RepairStatusMeta get RepairStatus => const _$RepairStatusMeta();
}

Serializer<RepairStatus> _$repairStatusSerializer = _$RepairStatusSerializer();

class _$RepairStatusSerializer implements PrimitiveSerializer<RepairStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'proposed': 'proposed',
    'approved': 'approved',
    'rejected': 'rejected',
    'superseded': 'superseded',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'proposed': 'proposed',
    'approved': 'approved',
    'rejected': 'rejected',
    'superseded': 'superseded',
  };

  @override
  final Iterable<Type> types = const <Type>[RepairStatus];
  @override
  final String wireName = 'RepairStatus';

  @override
  Object serialize(Serializers serializers, RepairStatus object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RepairStatus deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RepairStatus.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
