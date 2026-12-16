// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_format.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ExportFormat _$markdown = const ExportFormat._('markdown');
const ExportFormat _$epub = const ExportFormat._('epub');
const ExportFormat _$docx = const ExportFormat._('docx');

ExportFormat _$valueOf(String name) {
  switch (name) {
    case 'markdown':
      return _$markdown;
    case 'epub':
      return _$epub;
    case 'docx':
      return _$docx;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ExportFormat> _$values =
    BuiltSet<ExportFormat>(const <ExportFormat>[
  _$markdown,
  _$epub,
  _$docx,
]);

class _$ExportFormatMeta {
  const _$ExportFormatMeta();
  ExportFormat get markdown => _$markdown;
  ExportFormat get epub => _$epub;
  ExportFormat get docx => _$docx;
  ExportFormat valueOf(String name) => _$valueOf(name);
  BuiltSet<ExportFormat> get values => _$values;
}

abstract class _$ExportFormatMixin {
  // ignore: non_constant_identifier_names
  _$ExportFormatMeta get ExportFormat => const _$ExportFormatMeta();
}

Serializer<ExportFormat> _$exportFormatSerializer = _$ExportFormatSerializer();

class _$ExportFormatSerializer implements PrimitiveSerializer<ExportFormat> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'markdown': 'markdown',
    'epub': 'epub',
    'docx': 'docx',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'markdown': 'markdown',
    'epub': 'epub',
    'docx': 'docx',
  };

  @override
  final Iterable<Type> types = const <Type>[ExportFormat];
  @override
  final String wireName = 'ExportFormat';

  @override
  Object serialize(Serializers serializers, ExportFormat object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ExportFormat deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ExportFormat.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
