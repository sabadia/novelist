//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/genre.dart';
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/dialogue_format.dart';
import 'package:novelist_client/src/model/form.dart';
import 'package:novelist_client/src/model/dialect.dart';
import 'package:novelist_client/src/model/rating.dart';
import 'package:novelist_client/src/model/word_range.dart';
import 'package:novelist_client/src/model/lane.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'content_profile.g.dart';

/// ContentProfile
///
/// Properties:
/// * [chapterWords] 
/// * [dialect] 
/// * [dialogueFormat] 
/// * [form] 
/// * [genre] 
/// * [lanes] 
/// * [minAge] 
/// * [rating] 
@BuiltValue()
abstract class ContentProfile implements Built<ContentProfile, ContentProfileBuilder> {
  @BuiltValueField(wireName: r'chapter_words')
  WordRange? get chapterWords;

  @BuiltValueField(wireName: r'dialect')
  Dialect? get dialect;
  // enum dialectEnum {  en,  bn_bd,  bn_kolkata,  };

  @BuiltValueField(wireName: r'dialogue_format')
  DialogueFormat? get dialogueFormat;
  // enum dialogueFormatEnum {  quoted,  script,  };

  @BuiltValueField(wireName: r'form')
  Form? get form;
  // enum formEnum {  novel,  serial,  one_shot,  };

  @BuiltValueField(wireName: r'genre')
  Genre? get genre;
  // enum genreEnum {  literary,  erotica,  };

  @BuiltValueField(wireName: r'lanes')
  BuiltSet<Lane>? get lanes;

  @BuiltValueField(wireName: r'min_age')
  int? get minAge;

  @BuiltValueField(wireName: r'rating')
  Rating? get rating;
  // enum ratingEnum {  general,  mature,  explicit,  };

  ContentProfile._();

  factory ContentProfile([void updates(ContentProfileBuilder b)]) = _$ContentProfile;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ContentProfileBuilder b) => b
      ..dialogueFormat = DialogueFormat.quoted
      ..form = Form.novel
      ..genre = Genre.literary
      ..lanes = SetBuilder()
      ..minAge = 18
      ..rating = Rating.general;

  @BuiltValueSerializer(custom: true)
  static Serializer<ContentProfile> get serializer => _$ContentProfileSerializer();
}

class _$ContentProfileSerializer implements PrimitiveSerializer<ContentProfile> {
  @override
  final Iterable<Type> types = const [ContentProfile, _$ContentProfile];

  @override
  final String wireName = r'ContentProfile';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ContentProfile object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.chapterWords != null) {
      yield r'chapter_words';
      yield serializers.serialize(
        object.chapterWords,
        specifiedType: const FullType.nullable(WordRange),
      );
    }
    if (object.dialect != null) {
      yield r'dialect';
      yield serializers.serialize(
        object.dialect,
        specifiedType: const FullType.nullable(Dialect),
      );
    }
    if (object.dialogueFormat != null) {
      yield r'dialogue_format';
      yield serializers.serialize(
        object.dialogueFormat,
        specifiedType: const FullType(DialogueFormat),
      );
    }
    if (object.form != null) {
      yield r'form';
      yield serializers.serialize(
        object.form,
        specifiedType: const FullType(Form),
      );
    }
    if (object.genre != null) {
      yield r'genre';
      yield serializers.serialize(
        object.genre,
        specifiedType: const FullType(Genre),
      );
    }
    if (object.lanes != null) {
      yield r'lanes';
      yield serializers.serialize(
        object.lanes,
        specifiedType: const FullType(BuiltSet, [FullType(Lane)]),
      );
    }
    if (object.minAge != null) {
      yield r'min_age';
      yield serializers.serialize(
        object.minAge,
        specifiedType: const FullType(int),
      );
    }
    if (object.rating != null) {
      yield r'rating';
      yield serializers.serialize(
        object.rating,
        specifiedType: const FullType(Rating),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ContentProfile object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ContentProfileBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'chapter_words':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(WordRange),
          ) as WordRange?;
          if (valueDes == null) continue;
          result.chapterWords.replace(valueDes);
          break;
        case r'dialect':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Dialect),
          ) as Dialect?;
          if (valueDes == null) continue;
          result.dialect = valueDes;
          break;
        case r'dialogue_format':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DialogueFormat),
          ) as DialogueFormat?;
          if (valueDes == null) continue;
          result.dialogueFormat = valueDes;
          break;
        case r'form':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Form),
          ) as Form?;
          if (valueDes == null) continue;
          result.form = valueDes;
          break;
        case r'genre':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Genre),
          ) as Genre?;
          if (valueDes == null) continue;
          result.genre = valueDes;
          break;
        case r'lanes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltSet, [FullType(Lane)]),
          ) as BuiltSet<Lane>?;
          if (valueDes == null) continue;
          result.lanes.replace(valueDes);
          break;
        case r'min_age':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.minAge = valueDes;
          break;
        case r'rating':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Rating),
          ) as Rating?;
          if (valueDes == null) continue;
          result.rating = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ContentProfile deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ContentProfileBuilder();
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


