//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/manifest_entry.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'manifest.g.dart';

/// Manifest
///
/// Properties:
/// * [budgetTokens] 
/// * [digest] 
/// * [entries] 
/// * [prefixDigest] 
/// * [prefixTokens] 
/// * [usedTokens] 
@BuiltValue()
abstract class Manifest implements Built<Manifest, ManifestBuilder> {
  @BuiltValueField(wireName: r'budget_tokens')
  int get budgetTokens;

  @BuiltValueField(wireName: r'digest')
  String get digest;

  @BuiltValueField(wireName: r'entries')
  BuiltList<ManifestEntry> get entries;

  @BuiltValueField(wireName: r'prefix_digest')
  String get prefixDigest;

  @BuiltValueField(wireName: r'prefix_tokens')
  int get prefixTokens;

  @BuiltValueField(wireName: r'used_tokens')
  int get usedTokens;

  Manifest._();

  factory Manifest([void updates(ManifestBuilder b)]) = _$Manifest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ManifestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Manifest> get serializer => _$ManifestSerializer();
}

class _$ManifestSerializer implements PrimitiveSerializer<Manifest> {
  @override
  final Iterable<Type> types = const [Manifest, _$Manifest];

  @override
  final String wireName = r'Manifest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Manifest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'budget_tokens';
    yield serializers.serialize(
      object.budgetTokens,
      specifiedType: const FullType(int),
    );
    yield r'digest';
    yield serializers.serialize(
      object.digest,
      specifiedType: const FullType(String),
    );
    yield r'entries';
    yield serializers.serialize(
      object.entries,
      specifiedType: const FullType(BuiltList, [FullType(ManifestEntry)]),
    );
    yield r'prefix_digest';
    yield serializers.serialize(
      object.prefixDigest,
      specifiedType: const FullType(String),
    );
    yield r'prefix_tokens';
    yield serializers.serialize(
      object.prefixTokens,
      specifiedType: const FullType(int),
    );
    yield r'used_tokens';
    yield serializers.serialize(
      object.usedTokens,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Manifest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ManifestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'budget_tokens':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.budgetTokens = valueDes;
          break;
        case r'digest':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.digest = valueDes;
          break;
        case r'entries':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ManifestEntry)]),
          ) as BuiltList<ManifestEntry>;
          result.entries.replace(valueDes);
          break;
        case r'prefix_digest':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.prefixDigest = valueDes;
          break;
        case r'prefix_tokens':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.prefixTokens = valueDes;
          break;
        case r'used_tokens':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.usedTokens = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Manifest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ManifestBuilder();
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


