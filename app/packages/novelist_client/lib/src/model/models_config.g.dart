// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models_config.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelsConfig extends ModelsConfig {
  @override
  final ModelEntry? classifier;
  @override
  final EmbeddingEntry? embedding;
  @override
  final BuiltMap<String, BuiltList<ModelEntry>>? tiers;

  factory _$ModelsConfig([void Function(ModelsConfigBuilder)? updates]) =>
      (ModelsConfigBuilder()..update(updates))._build();

  _$ModelsConfig._({this.classifier, this.embedding, this.tiers}) : super._();
  @override
  ModelsConfig rebuild(void Function(ModelsConfigBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelsConfigBuilder toBuilder() => ModelsConfigBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelsConfig &&
        classifier == other.classifier &&
        embedding == other.embedding &&
        tiers == other.tiers;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, classifier.hashCode);
    _$hash = $jc(_$hash, embedding.hashCode);
    _$hash = $jc(_$hash, tiers.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelsConfig')
          ..add('classifier', classifier)
          ..add('embedding', embedding)
          ..add('tiers', tiers))
        .toString();
  }
}

class ModelsConfigBuilder
    implements Builder<ModelsConfig, ModelsConfigBuilder> {
  _$ModelsConfig? _$v;

  ModelEntryBuilder? _classifier;
  ModelEntryBuilder get classifier =>
      _$this._classifier ??= ModelEntryBuilder();
  set classifier(ModelEntryBuilder? classifier) =>
      _$this._classifier = classifier;

  EmbeddingEntryBuilder? _embedding;
  EmbeddingEntryBuilder get embedding =>
      _$this._embedding ??= EmbeddingEntryBuilder();
  set embedding(EmbeddingEntryBuilder? embedding) =>
      _$this._embedding = embedding;

  MapBuilder<String, BuiltList<ModelEntry>>? _tiers;
  MapBuilder<String, BuiltList<ModelEntry>> get tiers =>
      _$this._tiers ??= MapBuilder<String, BuiltList<ModelEntry>>();
  set tiers(MapBuilder<String, BuiltList<ModelEntry>>? tiers) =>
      _$this._tiers = tiers;

  ModelsConfigBuilder() {
    ModelsConfig._defaults(this);
  }

  ModelsConfigBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _classifier = $v.classifier?.toBuilder();
      _embedding = $v.embedding?.toBuilder();
      _tiers = $v.tiers?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelsConfig other) {
    _$v = other as _$ModelsConfig;
  }

  @override
  void update(void Function(ModelsConfigBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelsConfig build() => _build();

  _$ModelsConfig _build() {
    _$ModelsConfig _$result;
    try {
      _$result = _$v ??
          _$ModelsConfig._(
            classifier: _classifier?.build(),
            embedding: _embedding?.build(),
            tiers: _tiers?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'classifier';
        _classifier?.build();
        _$failedField = 'embedding';
        _embedding?.build();
        _$failedField = 'tiers';
        _tiers?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ModelsConfig', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
