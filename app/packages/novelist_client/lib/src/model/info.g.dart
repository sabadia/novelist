// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'info.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Info extends Info {
  @override
  final String apiVersion;
  @override
  final AppCompatibility app;
  @override
  final int configVersion;
  @override
  final BuiltMap<String, bool> features;
  @override
  final BuiltList<String> languages;
  @override
  final BuiltMap<String, int> limits;
  @override
  final int maxJobUsd;
  @override
  final int maxNovelUsd;
  @override
  final bool? modelsConfigured;
  @override
  final String name;
  @override
  final String version;

  factory _$Info([void Function(InfoBuilder)? updates]) =>
      (InfoBuilder()..update(updates))._build();

  _$Info._(
      {required this.apiVersion,
      required this.app,
      required this.configVersion,
      required this.features,
      required this.languages,
      required this.limits,
      required this.maxJobUsd,
      required this.maxNovelUsd,
      this.modelsConfigured,
      required this.name,
      required this.version})
      : super._();
  @override
  Info rebuild(void Function(InfoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InfoBuilder toBuilder() => InfoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Info &&
        apiVersion == other.apiVersion &&
        app == other.app &&
        configVersion == other.configVersion &&
        features == other.features &&
        languages == other.languages &&
        limits == other.limits &&
        maxJobUsd == other.maxJobUsd &&
        maxNovelUsd == other.maxNovelUsd &&
        modelsConfigured == other.modelsConfigured &&
        name == other.name &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, apiVersion.hashCode);
    _$hash = $jc(_$hash, app.hashCode);
    _$hash = $jc(_$hash, configVersion.hashCode);
    _$hash = $jc(_$hash, features.hashCode);
    _$hash = $jc(_$hash, languages.hashCode);
    _$hash = $jc(_$hash, limits.hashCode);
    _$hash = $jc(_$hash, maxJobUsd.hashCode);
    _$hash = $jc(_$hash, maxNovelUsd.hashCode);
    _$hash = $jc(_$hash, modelsConfigured.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Info')
          ..add('apiVersion', apiVersion)
          ..add('app', app)
          ..add('configVersion', configVersion)
          ..add('features', features)
          ..add('languages', languages)
          ..add('limits', limits)
          ..add('maxJobUsd', maxJobUsd)
          ..add('maxNovelUsd', maxNovelUsd)
          ..add('modelsConfigured', modelsConfigured)
          ..add('name', name)
          ..add('version', version))
        .toString();
  }
}

class InfoBuilder implements Builder<Info, InfoBuilder> {
  _$Info? _$v;

  String? _apiVersion;
  String? get apiVersion => _$this._apiVersion;
  set apiVersion(String? apiVersion) => _$this._apiVersion = apiVersion;

  AppCompatibilityBuilder? _app;
  AppCompatibilityBuilder get app => _$this._app ??= AppCompatibilityBuilder();
  set app(AppCompatibilityBuilder? app) => _$this._app = app;

  int? _configVersion;
  int? get configVersion => _$this._configVersion;
  set configVersion(int? configVersion) =>
      _$this._configVersion = configVersion;

  MapBuilder<String, bool>? _features;
  MapBuilder<String, bool> get features =>
      _$this._features ??= MapBuilder<String, bool>();
  set features(MapBuilder<String, bool>? features) =>
      _$this._features = features;

  ListBuilder<String>? _languages;
  ListBuilder<String> get languages =>
      _$this._languages ??= ListBuilder<String>();
  set languages(ListBuilder<String>? languages) =>
      _$this._languages = languages;

  MapBuilder<String, int>? _limits;
  MapBuilder<String, int> get limits =>
      _$this._limits ??= MapBuilder<String, int>();
  set limits(MapBuilder<String, int>? limits) => _$this._limits = limits;

  int? _maxJobUsd;
  int? get maxJobUsd => _$this._maxJobUsd;
  set maxJobUsd(int? maxJobUsd) => _$this._maxJobUsd = maxJobUsd;

  int? _maxNovelUsd;
  int? get maxNovelUsd => _$this._maxNovelUsd;
  set maxNovelUsd(int? maxNovelUsd) => _$this._maxNovelUsd = maxNovelUsd;

  bool? _modelsConfigured;
  bool? get modelsConfigured => _$this._modelsConfigured;
  set modelsConfigured(bool? modelsConfigured) =>
      _$this._modelsConfigured = modelsConfigured;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _version;
  String? get version => _$this._version;
  set version(String? version) => _$this._version = version;

  InfoBuilder() {
    Info._defaults(this);
  }

  InfoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _apiVersion = $v.apiVersion;
      _app = $v.app.toBuilder();
      _configVersion = $v.configVersion;
      _features = $v.features.toBuilder();
      _languages = $v.languages.toBuilder();
      _limits = $v.limits.toBuilder();
      _maxJobUsd = $v.maxJobUsd;
      _maxNovelUsd = $v.maxNovelUsd;
      _modelsConfigured = $v.modelsConfigured;
      _name = $v.name;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Info other) {
    _$v = other as _$Info;
  }

  @override
  void update(void Function(InfoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Info build() => _build();

  _$Info _build() {
    _$Info _$result;
    try {
      _$result = _$v ??
          _$Info._(
            apiVersion: BuiltValueNullFieldError.checkNotNull(
                apiVersion, r'Info', 'apiVersion'),
            app: app.build(),
            configVersion: BuiltValueNullFieldError.checkNotNull(
                configVersion, r'Info', 'configVersion'),
            features: features.build(),
            languages: languages.build(),
            limits: limits.build(),
            maxJobUsd: BuiltValueNullFieldError.checkNotNull(
                maxJobUsd, r'Info', 'maxJobUsd'),
            maxNovelUsd: BuiltValueNullFieldError.checkNotNull(
                maxNovelUsd, r'Info', 'maxNovelUsd'),
            modelsConfigured: modelsConfigured,
            name: BuiltValueNullFieldError.checkNotNull(name, r'Info', 'name'),
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'Info', 'version'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'app';
        app.build();

        _$failedField = 'features';
        features.build();
        _$failedField = 'languages';
        languages.build();
        _$failedField = 'limits';
        limits.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(r'Info', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
