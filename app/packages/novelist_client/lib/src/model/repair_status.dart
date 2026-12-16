//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'repair_status.g.dart';

class RepairStatus extends EnumClass {

  @BuiltValueEnumConst(wireName: r'proposed')
  static const RepairStatus proposed = _$proposed;
  @BuiltValueEnumConst(wireName: r'approved')
  static const RepairStatus approved = _$approved;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const RepairStatus rejected = _$rejected;
  @BuiltValueEnumConst(wireName: r'superseded')
  static const RepairStatus superseded = _$superseded;

  static Serializer<RepairStatus> get serializer => _$repairStatusSerializer;

  const RepairStatus._(String name): super(name);

  static BuiltSet<RepairStatus> get values => _$values;
  static RepairStatus valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class RepairStatusMixin = Object with _$RepairStatusMixin;

