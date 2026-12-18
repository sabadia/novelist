//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/novelist_application_routing_role.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'playbook.g.dart';

/// Playbook
///
/// Properties:
/// * [addendum] - Craft guidance for this novel's genre; may be empty.
/// * [instructions] - What the role is told, in the novel's language.
/// * [language] 
/// * [outputSchema] - The JSON Schema of the role's answer.
/// * [role] 
/// * [task] - The task text for the roles that need nothing but the novel; the scene roles get theirs from the scene endpoints.
@BuiltValue()
abstract class Playbook implements Built<Playbook, PlaybookBuilder> {
  /// Craft guidance for this novel's genre; may be empty.
  @BuiltValueField(wireName: r'addendum')
  String get addendum;

  /// What the role is told, in the novel's language.
  @BuiltValueField(wireName: r'instructions')
  String get instructions;

  @BuiltValueField(wireName: r'language')
  String get language;

  /// The JSON Schema of the role's answer.
  @BuiltValueField(wireName: r'output_schema')
  BuiltMap<String, JsonObject?> get outputSchema;

  @BuiltValueField(wireName: r'role')
  NovelistApplicationRoutingRole get role;
  // enum roleEnum {  architect,  outliner,  planner,  novelist,  extractor,  validator,  impact_checker,  summarizer,  editor,  };

  /// The task text for the roles that need nothing but the novel; the scene roles get theirs from the scene endpoints.
  @BuiltValueField(wireName: r'task')
  String? get task;

  Playbook._();

  factory Playbook([void updates(PlaybookBuilder b)]) = _$Playbook;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlaybookBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Playbook> get serializer => _$PlaybookSerializer();
}

class _$PlaybookSerializer implements PrimitiveSerializer<Playbook> {
  @override
  final Iterable<Type> types = const [Playbook, _$Playbook];

  @override
  final String wireName = r'Playbook';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Playbook object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'addendum';
    yield serializers.serialize(
      object.addendum,
      specifiedType: const FullType(String),
    );
    yield r'instructions';
    yield serializers.serialize(
      object.instructions,
      specifiedType: const FullType(String),
    );
    yield r'language';
    yield serializers.serialize(
      object.language,
      specifiedType: const FullType(String),
    );
    yield r'output_schema';
    yield serializers.serialize(
      object.outputSchema,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(NovelistApplicationRoutingRole),
    );
    yield r'task';
    yield object.task == null ? null : serializers.serialize(
      object.task,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Playbook object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PlaybookBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'addendum':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.addendum = valueDes;
          break;
        case r'instructions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.instructions = valueDes;
          break;
        case r'language':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.language = valueDes;
          break;
        case r'output_schema':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
          ) as BuiltMap<String, JsonObject?>;
          result.outputSchema.replace(valueDes);
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(NovelistApplicationRoutingRole),
          ) as NovelistApplicationRoutingRole;
          result.role = valueDes;
          break;
        case r'task':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.task = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Playbook deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlaybookBuilder();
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


