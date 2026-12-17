//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'issue_view.g.dart';

/// IssueView
///
/// Properties:
/// * [code] - A stable code, documented in the error reference.
/// * [message] 
/// * [path] - Where in the configuration, e.g. `tiers.premium[0].model`.
/// * [severity] 
@BuiltValue()
abstract class IssueView implements Built<IssueView, IssueViewBuilder> {
  /// A stable code, documented in the error reference.
  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'message')
  String get message;

  /// Where in the configuration, e.g. `tiers.premium[0].model`.
  @BuiltValueField(wireName: r'path')
  String get path;

  @BuiltValueField(wireName: r'severity')
  IssueViewSeverityEnum get severity;
  // enum severityEnum {  error,  warning,  info,  };

  IssueView._();

  factory IssueView([void updates(IssueViewBuilder b)]) = _$IssueView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IssueViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<IssueView> get serializer => _$IssueViewSerializer();
}

class _$IssueViewSerializer implements PrimitiveSerializer<IssueView> {
  @override
  final Iterable<Type> types = const [IssueView, _$IssueView];

  @override
  final String wireName = r'IssueView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IssueView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
    yield r'path';
    yield serializers.serialize(
      object.path,
      specifiedType: const FullType(String),
    );
    yield r'severity';
    yield serializers.serialize(
      object.severity,
      specifiedType: const FullType(IssueViewSeverityEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    IssueView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required IssueViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        case r'path':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.path = valueDes;
          break;
        case r'severity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(IssueViewSeverityEnum),
          ) as IssueViewSeverityEnum;
          result.severity = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  IssueView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IssueViewBuilder();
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


class IssueViewSeverityEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'error')
  static const IssueViewSeverityEnum error = _$issueViewSeverityEnum_error;
  @BuiltValueEnumConst(wireName: r'warning')
  static const IssueViewSeverityEnum warning = _$issueViewSeverityEnum_warning;
  @BuiltValueEnumConst(wireName: r'info')
  static const IssueViewSeverityEnum info = _$issueViewSeverityEnum_info;

  static Serializer<IssueViewSeverityEnum> get serializer => _$issueViewSeverityEnumSerializer;

  const IssueViewSeverityEnum._(String name): super(name);

  static BuiltSet<IssueViewSeverityEnum> get values => _$issueViewSeverityEnumValues;
  static IssueViewSeverityEnum valueOf(String name) => _$issueViewSeverityEnumValueOf(name);
}

