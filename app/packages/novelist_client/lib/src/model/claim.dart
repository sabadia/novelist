//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'claim.g.dart';

/// One fact the draft establishes, with the exact words that show it.  ``quote`` is copied from the draft; the program finds its position, so the model never has to count characters. ``subject`` and ``object_entity`` are entity ids from the supplied table.
///
/// Properties:
/// * [knownTo] 
/// * [objectEntity] 
/// * [objectValue] 
/// * [predicate] 
/// * [quote] 
/// * [subject] 
@BuiltValue()
abstract class Claim implements Built<Claim, ClaimBuilder> {
  @BuiltValueField(wireName: r'known_to')
  BuiltList<String>? get knownTo;

  @BuiltValueField(wireName: r'object_entity')
  String? get objectEntity;

  @BuiltValueField(wireName: r'object_value')
  String? get objectValue;

  @BuiltValueField(wireName: r'predicate')
  String get predicate;

  @BuiltValueField(wireName: r'quote')
  String get quote;

  @BuiltValueField(wireName: r'subject')
  String get subject;

  Claim._();

  factory Claim([void updates(ClaimBuilder b)]) = _$Claim;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ClaimBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Claim> get serializer => _$ClaimSerializer();
}

class _$ClaimSerializer implements PrimitiveSerializer<Claim> {
  @override
  final Iterable<Type> types = const [Claim, _$Claim];

  @override
  final String wireName = r'Claim';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Claim object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.knownTo != null) {
      yield r'known_to';
      yield serializers.serialize(
        object.knownTo,
        specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
      );
    }
    if (object.objectEntity != null) {
      yield r'object_entity';
      yield serializers.serialize(
        object.objectEntity,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.objectValue != null) {
      yield r'object_value';
      yield serializers.serialize(
        object.objectValue,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'predicate';
    yield serializers.serialize(
      object.predicate,
      specifiedType: const FullType(String),
    );
    yield r'quote';
    yield serializers.serialize(
      object.quote,
      specifiedType: const FullType(String),
    );
    yield r'subject';
    yield serializers.serialize(
      object.subject,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Claim object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ClaimBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'known_to':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.knownTo.replace(valueDes);
          break;
        case r'object_entity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.objectEntity = valueDes;
          break;
        case r'object_value':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.objectValue = valueDes;
          break;
        case r'predicate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.predicate = valueDes;
          break;
        case r'quote':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.quote = valueDes;
          break;
        case r'subject':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.subject = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Claim deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ClaimBuilder();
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


