//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/export_format.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'export_request.g.dart';

/// ExportRequest
///
/// Properties:
/// * [format] - markdown, epub or docx.
@BuiltValue()
abstract class ExportRequest implements Built<ExportRequest, ExportRequestBuilder> {
  /// markdown, epub or docx.
  @BuiltValueField(wireName: r'format')
  ExportFormat get format;
  // enum formatEnum {  markdown,  epub,  docx,  };

  ExportRequest._();

  factory ExportRequest([void updates(ExportRequestBuilder b)]) = _$ExportRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ExportRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ExportRequest> get serializer => _$ExportRequestSerializer();
}

class _$ExportRequestSerializer implements PrimitiveSerializer<ExportRequest> {
  @override
  final Iterable<Type> types = const [ExportRequest, _$ExportRequest];

  @override
  final String wireName = r'ExportRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ExportRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'format';
    yield serializers.serialize(
      object.format,
      specifiedType: const FullType(ExportFormat),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ExportRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ExportRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'format':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ExportFormat),
          ) as ExportFormat;
          result.format = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ExportRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ExportRequestBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


