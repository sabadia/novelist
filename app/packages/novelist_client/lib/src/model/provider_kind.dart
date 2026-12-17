//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'provider_kind.g.dart';

/// The kinds of provider a connection can be. Named apart from the models file's `Provider` so that a client generated from the API document has no type called `Provider` to clash with its own libraries; a test keeps the two lists equal.
class ProviderKind extends EnumClass {

  @BuiltValueEnumConst(wireName: r'anthropic')
  static const ProviderKind anthropic = _$anthropic;
  @BuiltValueEnumConst(wireName: r'gemini')
  static const ProviderKind gemini = _$gemini;
  @BuiltValueEnumConst(wireName: r'openai-compatible')
  static const ProviderKind openaiCompatible = _$openaiCompatible;
  @BuiltValueEnumConst(wireName: r'ollama')
  static const ProviderKind ollama = _$ollama;

  static Serializer<ProviderKind> get serializer => _$providerKindSerializer;

  const ProviderKind._(String name): super(name);

  static BuiltSet<ProviderKind> get values => _$values;
  static ProviderKind valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ProviderKindMixin = Object with _$ProviderKindMixin;

