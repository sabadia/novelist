// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ImportView extends ImportView {
  @override
  final int connectionsCreated;
  @override
  final int connectionsReused;
  @override
  final int keysStored;
  @override
  final ModelsConfig models;
  @override
  final BuiltList<String> notes;
  @override
  final int version;

  factory _$ImportView([void Function(ImportViewBuilder)? updates]) =>
      (ImportViewBuilder()..update(updates))._build();

  _$ImportView._(
      {required this.connectionsCreated,
      required this.connectionsReused,
      required this.keysStored,
      required this.models,
      required this.notes,
      required this.version})
      : super._();
  @override
  ImportView rebuild(void Function(ImportViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImportViewBuilder toBuilder() => ImportViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImportView &&
        connectionsCreated == other.connectionsCreated &&
        connectionsReused == other.connectionsReused &&
        keysStored == other.keysStored &&
        models == other.models &&
        notes == other.notes &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, connectionsCreated.hashCode);
    _$hash = $jc(_$hash, connectionsReused.hashCode);
    _$hash = $jc(_$hash, keysStored.hashCode);
    _$hash = $jc(_$hash, models.hashCode);
    _$hash = $jc(_$hash, notes.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImportView')
          ..add('connectionsCreated', connectionsCreated)
          ..add('connectionsReused', connectionsReused)
          ..add('keysStored', keysStored)
          ..add('models', models)
          ..add('notes', notes)
          ..add('version', version))
        .toString();
  }
}

class ImportViewBuilder implements Builder<ImportView, ImportViewBuilder> {
  _$ImportView? _$v;

  int? _connectionsCreated;
  int? get connectionsCreated => _$this._connectionsCreated;
  set connectionsCreated(int? connectionsCreated) =>
      _$this._connectionsCreated = connectionsCreated;

  int? _connectionsReused;
  int? get connectionsReused => _$this._connectionsReused;
  set connectionsReused(int? connectionsReused) =>
      _$this._connectionsReused = connectionsReused;

  int? _keysStored;
  int? get keysStored => _$this._keysStored;
  set keysStored(int? keysStored) => _$this._keysStored = keysStored;

  ModelsConfigBuilder? _models;
  ModelsConfigBuilder get models => _$this._models ??= ModelsConfigBuilder();
  set models(ModelsConfigBuilder? models) => _$this._models = models;

  ListBuilder<String>? _notes;
  ListBuilder<String> get notes => _$this._notes ??= ListBuilder<String>();
  set notes(ListBuilder<String>? notes) => _$this._notes = notes;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  ImportViewBuilder() {
    ImportView._defaults(this);
  }

  ImportViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _connectionsCreated = $v.connectionsCreated;
      _connectionsReused = $v.connectionsReused;
      _keysStored = $v.keysStored;
      _models = $v.models.toBuilder();
      _notes = $v.notes.toBuilder();
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImportView other) {
    _$v = other as _$ImportView;
  }

  @override
  void update(void Function(ImportViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImportView build() => _build();

  _$ImportView _build() {
    _$ImportView _$result;
    try {
      _$result = _$v ??
          _$ImportView._(
            connectionsCreated: BuiltValueNullFieldError.checkNotNull(
                connectionsCreated, r'ImportView', 'connectionsCreated'),
            connectionsReused: BuiltValueNullFieldError.checkNotNull(
                connectionsReused, r'ImportView', 'connectionsReused'),
            keysStored: BuiltValueNullFieldError.checkNotNull(
                keysStored, r'ImportView', 'keysStored'),
            models: models.build(),
            notes: notes.build(),
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'ImportView', 'version'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'models';
        models.build();
        _$failedField = 'notes';
        notes.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ImportView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
