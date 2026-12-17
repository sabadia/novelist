// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models_config_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ModelsConfigViewSource_Enum _$modelsConfigViewSourceEnum_database =
    const ModelsConfigViewSource_Enum._('database');
const ModelsConfigViewSource_Enum _$modelsConfigViewSourceEnum_file =
    const ModelsConfigViewSource_Enum._('file');
const ModelsConfigViewSource_Enum _$modelsConfigViewSourceEnum_none =
    const ModelsConfigViewSource_Enum._('none');

ModelsConfigViewSource_Enum _$modelsConfigViewSourceEnumValueOf(String name) {
  switch (name) {
    case 'database':
      return _$modelsConfigViewSourceEnum_database;
    case 'file':
      return _$modelsConfigViewSourceEnum_file;
    case 'none':
      return _$modelsConfigViewSourceEnum_none;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ModelsConfigViewSource_Enum> _$modelsConfigViewSourceEnumValues =
    BuiltSet<ModelsConfigViewSource_Enum>(const <ModelsConfigViewSource_Enum>[
  _$modelsConfigViewSourceEnum_database,
  _$modelsConfigViewSourceEnum_file,
  _$modelsConfigViewSourceEnum_none,
]);

Serializer<ModelsConfigViewSource_Enum> _$modelsConfigViewSourceEnumSerializer =
    _$ModelsConfigViewSource_EnumSerializer();

class _$ModelsConfigViewSource_EnumSerializer
    implements PrimitiveSerializer<ModelsConfigViewSource_Enum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'database': 'database',
    'file': 'file',
    'none': 'none',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'database': 'database',
    'file': 'file',
    'none': 'none',
  };

  @override
  final Iterable<Type> types = const <Type>[ModelsConfigViewSource_Enum];
  @override
  final String wireName = 'ModelsConfigViewSource_Enum';

  @override
  Object serialize(Serializers serializers, ModelsConfigViewSource_Enum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ModelsConfigViewSource_Enum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ModelsConfigViewSource_Enum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ModelsConfigView extends ModelsConfigView {
  @override
  final ModelsConfig? models;
  @override
  final ModelsConfigViewSource_Enum source_;
  @override
  final int version;

  factory _$ModelsConfigView(
          [void Function(ModelsConfigViewBuilder)? updates]) =>
      (ModelsConfigViewBuilder()..update(updates))._build();

  _$ModelsConfigView._(
      {this.models, required this.source_, required this.version})
      : super._();
  @override
  ModelsConfigView rebuild(void Function(ModelsConfigViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelsConfigViewBuilder toBuilder() =>
      ModelsConfigViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelsConfigView &&
        models == other.models &&
        source_ == other.source_ &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, models.hashCode);
    _$hash = $jc(_$hash, source_.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelsConfigView')
          ..add('models', models)
          ..add('source_', source_)
          ..add('version', version))
        .toString();
  }
}

class ModelsConfigViewBuilder
    implements Builder<ModelsConfigView, ModelsConfigViewBuilder> {
  _$ModelsConfigView? _$v;

  ModelsConfigBuilder? _models;
  ModelsConfigBuilder get models => _$this._models ??= ModelsConfigBuilder();
  set models(ModelsConfigBuilder? models) => _$this._models = models;

  ModelsConfigViewSource_Enum? _source_;
  ModelsConfigViewSource_Enum? get source_ => _$this._source_;
  set source_(ModelsConfigViewSource_Enum? source_) =>
      _$this._source_ = source_;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  ModelsConfigViewBuilder() {
    ModelsConfigView._defaults(this);
  }

  ModelsConfigViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _models = $v.models?.toBuilder();
      _source_ = $v.source_;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelsConfigView other) {
    _$v = other as _$ModelsConfigView;
  }

  @override
  void update(void Function(ModelsConfigViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelsConfigView build() => _build();

  _$ModelsConfigView _build() {
    _$ModelsConfigView _$result;
    try {
      _$result = _$v ??
          _$ModelsConfigView._(
            models: _models?.build(),
            source_: BuiltValueNullFieldError.checkNotNull(
                source_, r'ModelsConfigView', 'source_'),
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'ModelsConfigView', 'version'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'models';
        _models?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ModelsConfigView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
