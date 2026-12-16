// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tier_models.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TierModels extends TierModels {
  @override
  final BuiltList<String> models;
  @override
  final Tier tier;

  factory _$TierModels([void Function(TierModelsBuilder)? updates]) =>
      (TierModelsBuilder()..update(updates))._build();

  _$TierModels._({required this.models, required this.tier}) : super._();
  @override
  TierModels rebuild(void Function(TierModelsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TierModelsBuilder toBuilder() => TierModelsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TierModels && models == other.models && tier == other.tier;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, models.hashCode);
    _$hash = $jc(_$hash, tier.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TierModels')
          ..add('models', models)
          ..add('tier', tier))
        .toString();
  }
}

class TierModelsBuilder implements Builder<TierModels, TierModelsBuilder> {
  _$TierModels? _$v;

  ListBuilder<String>? _models;
  ListBuilder<String> get models => _$this._models ??= ListBuilder<String>();
  set models(ListBuilder<String>? models) => _$this._models = models;

  Tier? _tier;
  Tier? get tier => _$this._tier;
  set tier(Tier? tier) => _$this._tier = tier;

  TierModelsBuilder() {
    TierModels._defaults(this);
  }

  TierModelsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _models = $v.models.toBuilder();
      _tier = $v.tier;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TierModels other) {
    _$v = other as _$TierModels;
  }

  @override
  void update(void Function(TierModelsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TierModels build() => _build();

  _$TierModels _build() {
    _$TierModels _$result;
    try {
      _$result = _$v ??
          _$TierModels._(
            models: models.build(),
            tier: BuiltValueNullFieldError.checkNotNull(
                tier, r'TierModels', 'tier'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'models';
        models.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TierModels', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
