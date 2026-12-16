// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelsView extends ModelsView {
  @override
  final bool configured;
  @override
  final BuiltMap<String, Tier> defaults;
  @override
  final BuiltList<TierModels> tiers;

  factory _$ModelsView([void Function(ModelsViewBuilder)? updates]) =>
      (ModelsViewBuilder()..update(updates))._build();

  _$ModelsView._(
      {required this.configured, required this.defaults, required this.tiers})
      : super._();
  @override
  ModelsView rebuild(void Function(ModelsViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelsViewBuilder toBuilder() => ModelsViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelsView &&
        configured == other.configured &&
        defaults == other.defaults &&
        tiers == other.tiers;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, configured.hashCode);
    _$hash = $jc(_$hash, defaults.hashCode);
    _$hash = $jc(_$hash, tiers.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelsView')
          ..add('configured', configured)
          ..add('defaults', defaults)
          ..add('tiers', tiers))
        .toString();
  }
}

class ModelsViewBuilder implements Builder<ModelsView, ModelsViewBuilder> {
  _$ModelsView? _$v;

  bool? _configured;
  bool? get configured => _$this._configured;
  set configured(bool? configured) => _$this._configured = configured;

  MapBuilder<String, Tier>? _defaults;
  MapBuilder<String, Tier> get defaults =>
      _$this._defaults ??= MapBuilder<String, Tier>();
  set defaults(MapBuilder<String, Tier>? defaults) =>
      _$this._defaults = defaults;

  ListBuilder<TierModels>? _tiers;
  ListBuilder<TierModels> get tiers =>
      _$this._tiers ??= ListBuilder<TierModels>();
  set tiers(ListBuilder<TierModels>? tiers) => _$this._tiers = tiers;

  ModelsViewBuilder() {
    ModelsView._defaults(this);
  }

  ModelsViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _configured = $v.configured;
      _defaults = $v.defaults.toBuilder();
      _tiers = $v.tiers.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelsView other) {
    _$v = other as _$ModelsView;
  }

  @override
  void update(void Function(ModelsViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelsView build() => _build();

  _$ModelsView _build() {
    _$ModelsView _$result;
    try {
      _$result = _$v ??
          _$ModelsView._(
            configured: BuiltValueNullFieldError.checkNotNull(
                configured, r'ModelsView', 'configured'),
            defaults: defaults.build(),
            tiers: tiers.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'defaults';
        defaults.build();
        _$failedField = 'tiers';
        tiers.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ModelsView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
