//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'import_body.g.dart';

/// ImportBody
///
/// Properties:
/// * [overwrite] - Replace a configuration that is already saved.
@BuiltValue()
abstract class ImportBody implements Built<ImportBody, ImportBodyBuilder> {
  /// Replace a configuration that is already saved.
  @BuiltValueField(wireName: r'overwrite')
  bool? get overwrite;

  ImportBody._();

  factory ImportBody([void updates(ImportBodyBuilder b)]) = _$ImportBody;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ImportBodyBuilder b) => b
      ..overwrite = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<ImportBody> get serializer => _$ImportBodySerializer();
}

class _$ImportBodySerializer implements PrimitiveSerializer<ImportBody> {
  @override
  final Iterable<Type> types = const [ImportBody, _$ImportBody];

  @override
  final String wireName = r'ImportBody';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ImportBody object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.overwrite != null) {
      yield r'overwrite';
      yield serializers.serialize(
        object.overwrite,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ImportBody object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ImportBodyBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'overwrite':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.overwrite = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ImportBody deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ImportBodyBuilder();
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


