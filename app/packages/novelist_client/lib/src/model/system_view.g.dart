// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'system_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SystemViewSource_Enum _$systemViewSourceEnum_database =
    const SystemViewSource_Enum._('database');
const SystemViewSource_Enum _$systemViewSourceEnum_default_ =
    const SystemViewSource_Enum._('default_');

SystemViewSource_Enum _$systemViewSourceEnumValueOf(String name) {
  switch (name) {
    case 'database':
      return _$systemViewSourceEnum_database;
    case 'default_':
      return _$systemViewSourceEnum_default_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SystemViewSource_Enum> _$systemViewSourceEnumValues =
    BuiltSet<SystemViewSource_Enum>(const <SystemViewSource_Enum>[
  _$systemViewSourceEnum_database,
  _$systemViewSourceEnum_default_,
]);

Serializer<SystemViewSource_Enum> _$systemViewSourceEnumSerializer =
    _$SystemViewSource_EnumSerializer();

class _$SystemViewSource_EnumSerializer
    implements PrimitiveSerializer<SystemViewSource_Enum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'database': 'database',
    'default_': 'default',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'database': 'database',
    'default': 'default_',
  };

  @override
  final Iterable<Type> types = const <Type>[SystemViewSource_Enum];
  @override
  final String wireName = 'SystemViewSource_Enum';

  @override
  Object serialize(Serializers serializers, SystemViewSource_Enum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SystemViewSource_Enum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SystemViewSource_Enum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SystemView extends SystemView {
  @override
  final SystemSettings settings;
  @override
  final SystemViewSource_Enum source_;
  @override
  final int version;

  factory _$SystemView([void Function(SystemViewBuilder)? updates]) =>
      (SystemViewBuilder()..update(updates))._build();

  _$SystemView._(
      {required this.settings, required this.source_, required this.version})
      : super._();
  @override
  SystemView rebuild(void Function(SystemViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SystemViewBuilder toBuilder() => SystemViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SystemView &&
        settings == other.settings &&
        source_ == other.source_ &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, settings.hashCode);
    _$hash = $jc(_$hash, source_.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SystemView')
          ..add('settings', settings)
          ..add('source_', source_)
          ..add('version', version))
        .toString();
  }
}

class SystemViewBuilder implements Builder<SystemView, SystemViewBuilder> {
  _$SystemView? _$v;

  SystemSettingsBuilder? _settings;
  SystemSettingsBuilder get settings =>
      _$this._settings ??= SystemSettingsBuilder();
  set settings(SystemSettingsBuilder? settings) => _$this._settings = settings;

  SystemViewSource_Enum? _source_;
  SystemViewSource_Enum? get source_ => _$this._source_;
  set source_(SystemViewSource_Enum? source_) => _$this._source_ = source_;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  SystemViewBuilder() {
    SystemView._defaults(this);
  }

  SystemViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _settings = $v.settings.toBuilder();
      _source_ = $v.source_;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SystemView other) {
    _$v = other as _$SystemView;
  }

  @override
  void update(void Function(SystemViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SystemView build() => _build();

  _$SystemView _build() {
    _$SystemView _$result;
    try {
      _$result = _$v ??
          _$SystemView._(
            settings: settings.build(),
            source_: BuiltValueNullFieldError.checkNotNull(
                source_, r'SystemView', 'source_'),
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'SystemView', 'version'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'settings';
        settings.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SystemView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
