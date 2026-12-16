//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'job_kind.g.dart';

class JobKind extends EnumClass {

  @BuiltValueEnumConst(wireName: r'setup')
  static const JobKind setup = _$setup;
  @BuiltValueEnumConst(wireName: r'generate')
  static const JobKind generate = _$generate;
  @BuiltValueEnumConst(wireName: r'export')
  static const JobKind export_ = _$export_;
  @BuiltValueEnumConst(wireName: r'repair')
  static const JobKind repair = _$repair;
  @BuiltValueEnumConst(wireName: r'revise')
  static const JobKind revise = _$revise;

  static Serializer<JobKind> get serializer => _$jobKindSerializer;

  const JobKind._(String name): super(name);

  static BuiltSet<JobKind> get values => _$values;
  static JobKind valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class JobKindMixin = Object with _$JobKindMixin;

