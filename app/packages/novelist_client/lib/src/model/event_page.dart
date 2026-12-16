//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/src/model/job_status.dart';
import 'package:novelist_client/src/model/event_view.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'event_page.g.dart';

/// EventPage
///
/// Properties:
/// * [cursor] - Send as `after` next time; equals `after` when nothing is new.
/// * [items] 
/// * [status] - The job's status now, so a poller knows when to stop.
@BuiltValue()
abstract class EventPage implements Built<EventPage, EventPageBuilder> {
  /// Send as `after` next time; equals `after` when nothing is new.
  @BuiltValueField(wireName: r'cursor')
  int get cursor;

  @BuiltValueField(wireName: r'items')
  BuiltList<EventView> get items;

  /// The job's status now, so a poller knows when to stop.
  @BuiltValueField(wireName: r'status')
  JobStatus get status;
  // enum statusEnum {  queued,  running,  waiting_for_approval,  paused_for_budget,  succeeded,  failed,  cancelled,  };

  EventPage._();

  factory EventPage([void updates(EventPageBuilder b)]) = _$EventPage;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EventPageBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EventPage> get serializer => _$EventPageSerializer();
}

class _$EventPageSerializer implements PrimitiveSerializer<EventPage> {
  @override
  final Iterable<Type> types = const [EventPage, _$EventPage];

  @override
  final String wireName = r'EventPage';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EventPage object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'cursor';
    yield serializers.serialize(
      object.cursor,
      specifiedType: const FullType(int),
    );
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(EventView)]),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(JobStatus),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    EventPage object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EventPageBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'cursor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.cursor = valueDes;
          break;
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(EventView)]),
          ) as BuiltList<EventView>;
          result.items.replace(valueDes);
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(JobStatus),
          ) as JobStatus;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EventPage deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EventPageBuilder();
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


