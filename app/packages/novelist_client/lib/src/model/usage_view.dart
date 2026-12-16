//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:novelist_client/src/model/role_usage_view.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'usage_view.g.dart';

/// UsageView
///
/// Properties:
/// * [budgetUsd] - The cap that applies, if any.
/// * [inFlightUsd] - Reserved for a call of a job that is still working.
/// * [remainingUsd] 
/// * [roles] 
/// * [settledUsd] - Billed and known.
/// * [totalUsd] - What the cap counts: settled + in flight + unresolved.
/// * [unresolvedUsd] - Reserved for a call that never settled after its job ended: it may have been billed, so it counts against the cap.
/// * [usdPerThousandWords] 
/// * [words] - Words in the manuscript now; absent for one job.
@BuiltValue()
abstract class UsageView implements Built<UsageView, UsageViewBuilder> {
  /// The cap that applies, if any.
  @BuiltValueField(wireName: r'budget_usd')
  String? get budgetUsd;

  /// Reserved for a call of a job that is still working.
  @BuiltValueField(wireName: r'in_flight_usd')
  String get inFlightUsd;

  @BuiltValueField(wireName: r'remaining_usd')
  String? get remainingUsd;

  @BuiltValueField(wireName: r'roles')
  BuiltList<RoleUsageView> get roles;

  /// Billed and known.
  @BuiltValueField(wireName: r'settled_usd')
  String get settledUsd;

  /// What the cap counts: settled + in flight + unresolved.
  @BuiltValueField(wireName: r'total_usd')
  String get totalUsd;

  /// Reserved for a call that never settled after its job ended: it may have been billed, so it counts against the cap.
  @BuiltValueField(wireName: r'unresolved_usd')
  String get unresolvedUsd;

  @BuiltValueField(wireName: r'usd_per_thousand_words')
  String? get usdPerThousandWords;

  /// Words in the manuscript now; absent for one job.
  @BuiltValueField(wireName: r'words')
  int? get words;

  UsageView._();

  factory UsageView([void updates(UsageViewBuilder b)]) = _$UsageView;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UsageViewBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UsageView> get serializer => _$UsageViewSerializer();
}

class _$UsageViewSerializer implements PrimitiveSerializer<UsageView> {
  @override
  final Iterable<Type> types = const [UsageView, _$UsageView];

  @override
  final String wireName = r'UsageView';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UsageView object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'budget_usd';
    yield object.budgetUsd == null ? null : serializers.serialize(
      object.budgetUsd,
      specifiedType: const FullType.nullable(String),
    );
    yield r'in_flight_usd';
    yield serializers.serialize(
      object.inFlightUsd,
      specifiedType: const FullType(String),
    );
    yield r'remaining_usd';
    yield object.remainingUsd == null ? null : serializers.serialize(
      object.remainingUsd,
      specifiedType: const FullType.nullable(String),
    );
    yield r'roles';
    yield serializers.serialize(
      object.roles,
      specifiedType: const FullType(BuiltList, [FullType(RoleUsageView)]),
    );
    yield r'settled_usd';
    yield serializers.serialize(
      object.settledUsd,
      specifiedType: const FullType(String),
    );
    yield r'total_usd';
    yield serializers.serialize(
      object.totalUsd,
      specifiedType: const FullType(String),
    );
    yield r'unresolved_usd';
    yield serializers.serialize(
      object.unresolvedUsd,
      specifiedType: const FullType(String),
    );
    yield r'usd_per_thousand_words';
    yield object.usdPerThousandWords == null ? null : serializers.serialize(
      object.usdPerThousandWords,
      specifiedType: const FullType.nullable(String),
    );
    yield r'words';
    yield object.words == null ? null : serializers.serialize(
      object.words,
      specifiedType: const FullType.nullable(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    UsageView object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UsageViewBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'budget_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.budgetUsd = valueDes;
          break;
        case r'in_flight_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.inFlightUsd = valueDes;
          break;
        case r'remaining_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.remainingUsd = valueDes;
          break;
        case r'roles':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RoleUsageView)]),
          ) as BuiltList<RoleUsageView>;
          result.roles.replace(valueDes);
          break;
        case r'settled_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.settledUsd = valueDes;
          break;
        case r'total_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.totalUsd = valueDes;
          break;
        case r'unresolved_usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.unresolvedUsd = valueDes;
          break;
        case r'usd_per_thousand_words':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.usdPerThousandWords = valueDes;
          break;
        case r'words':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.words = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UsageView deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UsageViewBuilder();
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


