//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/content_profile.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'novel_create.g.dart';

/// NovelCreate
///
/// Properties:
/// * [content] - The genre, rating, form and lanes. An explicit novel needs the server's adult-content switch on and a token the owner allowed explicit novels.
/// * [language] 
/// * [premise] 
/// * [styleGuide] 
/// * [title] 
@BuiltValue()
abstract class NovelCreate implements Built<NovelCreate, NovelCreateBuilder> {
  /// The genre, rating, form and lanes. An explicit novel needs the server's adult-content switch on and a token the owner allowed explicit novels.
  @BuiltValueField(wireName: r'content')
  ContentProfile? get content;

  @BuiltValueField(wireName: r'language')
  NovelCreateLanguageEnum get language;
  // enum languageEnum {  en,  bn,  };

  @BuiltValueField(wireName: r'premise')
  String? get premise;

  @BuiltValueField(wireName: r'style_guide')
  String? get styleGuide;

  @BuiltValueField(wireName: r'title')
  String get title;

  NovelCreate._();

  factory NovelCreate([void updates(NovelCreateBuilder b)]) = _$NovelCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NovelCreateBuilder b) => b
      ..premise = ''
      ..styleGuide = '';

  @BuiltValueSerializer(custom: true)
  static Serializer<NovelCreate> get serializer => _$NovelCreateSerializer();
}

class _$NovelCreateSerializer implements PrimitiveSerializer<NovelCreate> {
  @override
  final Iterable<Type> types = const [NovelCreate, _$NovelCreate];

  @override
  final String wireName = r'NovelCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NovelCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.content != null) {
      yield r'content';
      yield serializers.serialize(
        object.content,
        specifiedType: const FullType(ContentProfile),
      );
    }
    yield r'language';
    yield serializers.serialize(
      object.language,
      specifiedType: const FullType(NovelCreateLanguageEnum),
    );
    if (object.premise != null) {
      yield r'premise';
      yield serializers.serialize(
        object.premise,
        specifiedType: const FullType(String),
      );
    }
    if (object.styleGuide != null) {
      yield r'style_guide';
      yield serializers.serialize(
        object.styleGuide,
        specifiedType: const FullType(String),
      );
    }
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    NovelCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required NovelCreateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'content':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ContentProfile),
          ) as ContentProfile?;
          if (valueDes == null) continue;
          result.content.replace(valueDes);
          break;
        case r'language':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(NovelCreateLanguageEnum),
          ) as NovelCreateLanguageEnum;
          result.language = valueDes;
          break;
        case r'premise':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.premise = valueDes;
          break;
        case r'style_guide':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.styleGuide = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NovelCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NovelCreateBuilder();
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


class NovelCreateLanguageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'en')
  static const NovelCreateLanguageEnum en = _$novelCreateLanguageEnum_en;
  @BuiltValueEnumConst(wireName: r'bn')
  static const NovelCreateLanguageEnum bn = _$novelCreateLanguageEnum_bn;

  static Serializer<NovelCreateLanguageEnum> get serializer => _$novelCreateLanguageEnumSerializer;

  const NovelCreateLanguageEnum._(String name): super(name);

  static BuiltSet<NovelCreateLanguageEnum> get values => _$novelCreateLanguageEnumValues;
  static NovelCreateLanguageEnum valueOf(String name) => _$novelCreateLanguageEnumValueOf(name);
}

