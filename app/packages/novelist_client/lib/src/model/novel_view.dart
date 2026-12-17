//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/content_profile.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'novel_view.g.dart';

/// NovelView
///
/// Properties:
/// * [arcs] 
/// * [content] 
/// * [id] 
/// * [language] 
/// * [premise] 
/// * [styleGuide] 
/// * [title] 
/// * [version] 
/// * [worldRules] 
@BuiltValue()
abstract class NovelView implements Built<NovelView, NovelViewBuilder> {
  @BuiltValueField(wireName: r'arcs')
  BuiltList<String> get arcs;

  @BuiltValueField(wireName: r'content')
  ContentProfile get content;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'language')
  NovelViewLanguageEnum get language;
  // enum languageEnum {  en,  bn,  };

  @BuiltValueField(wireName: r'premise')
  String get premise;

  @BuiltValueField(wireName: r'style_guide')
  String get styleGuide;

  @BuiltValueField(wireName: r'title')
  String get title;

  @BuiltValueField(wireName: r'version')
  int get version;

  @BuiltValueField(wireName: r'world_rules')
  BuiltList<String> get worldRules;

  NovelView._();

  factory NovelView([void updates(NovelViewBuilder b)]) = _$NovelView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(NovelViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<NovelView> get serializer => _$NovelViewSerializer();
}

class _$NovelViewSerializer implements PrimitiveSerializer<NovelView> {
  @override
  final Iterable<Type> types = const [NovelView, _$NovelView];

  @override
  final String wireName = r'NovelView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    NovelView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'arcs';
    yield serializers.serialize(
      object.arcs,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'content';
    yield serializers.serialize(
      object.content,
      specifiedType: const FullType(ContentProfile),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'language';
    yield serializers.serialize(
      object.language,
      specifiedType: const FullType(NovelViewLanguageEnum),
    );
    yield r'premise';
    yield serializers.serialize(
      object.premise,
      specifiedType: const FullType(String),
    );
    yield r'style_guide';
    yield serializers.serialize(
      object.styleGuide,
      specifiedType: const FullType(String),
    );
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
    yield r'world_rules';
    yield serializers.serialize(
      object.worldRules,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    NovelView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required NovelViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'arcs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.arcs.replace(valueDes);
          break;
        case r'content':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ContentProfile),
          ) as ContentProfile;
          result.content.replace(valueDes);
          break;
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'language':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(NovelViewLanguageEnum),
          ) as NovelViewLanguageEnum;
          result.language = valueDes;
          break;
        case r'premise':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.premise = valueDes;
          break;
        case r'style_guide':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.styleGuide = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        case r'world_rules':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.worldRules.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  NovelView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = NovelViewBuilder();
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


class NovelViewLanguageEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'en')
  static const NovelViewLanguageEnum en = _$novelViewLanguageEnum_en;
  @BuiltValueEnumConst(wireName: r'bn')
  static const NovelViewLanguageEnum bn = _$novelViewLanguageEnum_bn;

  static Serializer<NovelViewLanguageEnum> get serializer => _$novelViewLanguageEnumSerializer;

  const NovelViewLanguageEnum._(String name): super(name);

  static BuiltSet<NovelViewLanguageEnum> get values => _$novelViewLanguageEnumValues;
  static NovelViewLanguageEnum valueOf(String name) => _$novelViewLanguageEnumValueOf(name);
}

