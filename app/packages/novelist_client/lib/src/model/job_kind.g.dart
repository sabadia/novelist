// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_kind.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const JobKind _$setup = const JobKind._('setup');
const JobKind _$generate = const JobKind._('generate');
const JobKind _$export_ = const JobKind._('export_');
const JobKind _$repair = const JobKind._('repair');
const JobKind _$revise = const JobKind._('revise');

JobKind _$valueOf(String name) {
  switch (name) {
    case 'setup':
      return _$setup;
    case 'generate':
      return _$generate;
    case 'export_':
      return _$export_;
    case 'repair':
      return _$repair;
    case 'revise':
      return _$revise;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<JobKind> _$values = BuiltSet<JobKind>(const <JobKind>[
  _$setup,
  _$generate,
  _$export_,
  _$repair,
  _$revise,
]);

class _$JobKindMeta {
  const _$JobKindMeta();
  JobKind get setup => _$setup;
  JobKind get generate => _$generate;
  JobKind get export_ => _$export_;
  JobKind get repair => _$repair;
  JobKind get revise => _$revise;
  JobKind valueOf(String name) => _$valueOf(name);
  BuiltSet<JobKind> get values => _$values;
}

abstract class _$JobKindMixin {
  // ignore: non_constant_identifier_names
  _$JobKindMeta get JobKind => const _$JobKindMeta();
}

Serializer<JobKind> _$jobKindSerializer = _$JobKindSerializer();

class _$JobKindSerializer implements PrimitiveSerializer<JobKind> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'setup': 'setup',
    'generate': 'generate',
    'export_': 'export',
    'repair': 'repair',
    'revise': 'revise',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'setup': 'setup',
    'generate': 'generate',
    'export': 'export_',
    'repair': 'repair',
    'revise': 'revise',
  };

  @override
  final Iterable<Type> types = const <Type>[JobKind];
  @override
  final String wireName = 'JobKind';

  @override
  Object serialize(Serializers serializers, JobKind object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  JobKind deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      JobKind.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
