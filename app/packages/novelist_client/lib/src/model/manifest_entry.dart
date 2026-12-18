//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'manifest_entry.g.dart';

/// What happened to one packet. No prose.
///
/// Properties:
/// * [itemsAvailable] 
/// * [itemsIncluded] 
/// * [outcome] 
/// * [packet] 
/// * [sourceIds] 
/// * [tokens] 
@BuiltValue()
abstract class ManifestEntry implements Built<ManifestEntry, ManifestEntryBuilder> {
  @BuiltValueField(wireName: r'items_available')
  int get itemsAvailable;

  @BuiltValueField(wireName: r'items_included')
  int get itemsIncluded;

  @BuiltValueField(wireName: r'outcome')
  ManifestEntryOutcomeEnum get outcome;
  // enum outcomeEnum {  included,  trimmed,  omitted,  };

  @BuiltValueField(wireName: r'packet')
  String get packet;

  @BuiltValueField(wireName: r'source_ids')
  BuiltList<String>? get sourceIds;

  @BuiltValueField(wireName: r'tokens')
  int get tokens;

  ManifestEntry._();

  factory ManifestEntry([void updates(ManifestEntryBuilder b)]) = _$ManifestEntry;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ManifestEntryBuilder b) => b
      ..sourceIds = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<ManifestEntry> get serializer => _$ManifestEntrySerializer();
}

class _$ManifestEntrySerializer implements PrimitiveSerializer<ManifestEntry> {
  @override
  final Iterable<Type> types = const [ManifestEntry, _$ManifestEntry];

  @override
  final String wireName = r'ManifestEntry';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ManifestEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items_available';
    yield serializers.serialize(
      object.itemsAvailable,
      specifiedType: const FullType(int),
    );
    yield r'items_included';
    yield serializers.serialize(
      object.itemsIncluded,
      specifiedType: const FullType(int),
    );
    yield r'outcome';
    yield serializers.serialize(
      object.outcome,
      specifiedType: const FullType(ManifestEntryOutcomeEnum),
    );
    yield r'packet';
    yield serializers.serialize(
      object.packet,
      specifiedType: const FullType(String),
    );
    if (object.sourceIds != null) {
      yield r'source_ids';
      yield serializers.serialize(
        object.sourceIds,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    yield r'tokens';
    yield serializers.serialize(
      object.tokens,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ManifestEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ManifestEntryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items_available':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.itemsAvailable = valueDes;
          break;
        case r'items_included':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.itemsIncluded = valueDes;
          break;
        case r'outcome':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ManifestEntryOutcomeEnum),
          ) as ManifestEntryOutcomeEnum;
          result.outcome = valueDes;
          break;
        case r'packet':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.packet = valueDes;
          break;
        case r'source_ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(String)]),
          ) as BuiltList<String>?;
          if (valueDes == null) continue;
          result.sourceIds.replace(valueDes);
          break;
        case r'tokens':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.tokens = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ManifestEntry deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ManifestEntryBuilder();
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


class ManifestEntryOutcomeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'included')
  static const ManifestEntryOutcomeEnum included = _$manifestEntryOutcomeEnum_included;
  @BuiltValueEnumConst(wireName: r'trimmed')
  static const ManifestEntryOutcomeEnum trimmed = _$manifestEntryOutcomeEnum_trimmed;
  @BuiltValueEnumConst(wireName: r'omitted')
  static const ManifestEntryOutcomeEnum omitted = _$manifestEntryOutcomeEnum_omitted;

  static Serializer<ManifestEntryOutcomeEnum> get serializer => _$manifestEntryOutcomeEnumSerializer;

  const ManifestEntryOutcomeEnum._(String name): super(name);

  static BuiltSet<ManifestEntryOutcomeEnum> get values => _$manifestEntryOutcomeEnumValues;
  static ManifestEntryOutcomeEnum valueOf(String name) => _$manifestEntryOutcomeEnumValueOf(name);
}

