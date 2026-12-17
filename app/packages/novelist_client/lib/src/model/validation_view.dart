//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/issue_view.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'validation_view.g.dart';

/// ValidationView
///
/// Properties:
/// * [issues] 
/// * [ok] - No finding is an error.
@BuiltValue()
abstract class ValidationView implements Built<ValidationView, ValidationViewBuilder> {
  @BuiltValueField(wireName: r'issues')
  BuiltList<IssueView> get issues;

  /// No finding is an error.
  @BuiltValueField(wireName: r'ok')
  bool get ok;

  ValidationView._();

  factory ValidationView([void updates(ValidationViewBuilder b)]) = _$ValidationView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ValidationViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ValidationView> get serializer => _$ValidationViewSerializer();
}

class _$ValidationViewSerializer implements PrimitiveSerializer<ValidationView> {
  @override
  final Iterable<Type> types = const [ValidationView, _$ValidationView];

  @override
  final String wireName = r'ValidationView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ValidationView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'issues';
    yield serializers.serialize(
      object.issues,
      specifiedType: const FullType(BuiltList, [FullType(IssueView)]),
    );
    yield r'ok';
    yield serializers.serialize(
      object.ok,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ValidationView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ValidationViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'issues':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(IssueView)]),
          ) as BuiltList<IssueView>;
          result.issues.replace(valueDes);
          break;
        case r'ok':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.ok = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ValidationView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ValidationViewBuilder();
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


