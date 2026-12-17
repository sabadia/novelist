// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scene_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SceneSummary extends SceneSummary {
  @override
  final String brief;
  @override
  final String chapterId;
  @override
  final int? heat;
  @override
  final String id;
  @override
  final int ordinal;
  @override
  final String? revisionId;
  @override
  final bool? stale;
  @override
  final int version;

  factory _$SceneSummary([void Function(SceneSummaryBuilder)? updates]) =>
      (SceneSummaryBuilder()..update(updates))._build();

  _$SceneSummary._(
      {required this.brief,
      required this.chapterId,
      this.heat,
      required this.id,
      required this.ordinal,
      this.revisionId,
      this.stale,
      required this.version})
      : super._();
  @override
  SceneSummary rebuild(void Function(SceneSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SceneSummaryBuilder toBuilder() => SceneSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SceneSummary &&
        brief == other.brief &&
        chapterId == other.chapterId &&
        heat == other.heat &&
        id == other.id &&
        ordinal == other.ordinal &&
        revisionId == other.revisionId &&
        stale == other.stale &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, brief.hashCode);
    _$hash = $jc(_$hash, chapterId.hashCode);
    _$hash = $jc(_$hash, heat.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, ordinal.hashCode);
    _$hash = $jc(_$hash, revisionId.hashCode);
    _$hash = $jc(_$hash, stale.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SceneSummary')
          ..add('brief', brief)
          ..add('chapterId', chapterId)
          ..add('heat', heat)
          ..add('id', id)
          ..add('ordinal', ordinal)
          ..add('revisionId', revisionId)
          ..add('stale', stale)
          ..add('version', version))
        .toString();
  }
}

class SceneSummaryBuilder
    implements Builder<SceneSummary, SceneSummaryBuilder> {
  _$SceneSummary? _$v;

  String? _brief;
  String? get brief => _$this._brief;
  set brief(String? brief) => _$this._brief = brief;

  String? _chapterId;
  String? get chapterId => _$this._chapterId;
  set chapterId(String? chapterId) => _$this._chapterId = chapterId;

  int? _heat;
  int? get heat => _$this._heat;
  set heat(int? heat) => _$this._heat = heat;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  int? _ordinal;
  int? get ordinal => _$this._ordinal;
  set ordinal(int? ordinal) => _$this._ordinal = ordinal;

  String? _revisionId;
  String? get revisionId => _$this._revisionId;
  set revisionId(String? revisionId) => _$this._revisionId = revisionId;

  bool? _stale;
  bool? get stale => _$this._stale;
  set stale(bool? stale) => _$this._stale = stale;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  SceneSummaryBuilder() {
    SceneSummary._defaults(this);
  }

  SceneSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _brief = $v.brief;
      _chapterId = $v.chapterId;
      _heat = $v.heat;
      _id = $v.id;
      _ordinal = $v.ordinal;
      _revisionId = $v.revisionId;
      _stale = $v.stale;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SceneSummary other) {
    _$v = other as _$SceneSummary;
  }

  @override
  void update(void Function(SceneSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SceneSummary build() => _build();

  _$SceneSummary _build() {
    final _$result = _$v ??
        _$SceneSummary._(
          brief: BuiltValueNullFieldError.checkNotNull(
              brief, r'SceneSummary', 'brief'),
          chapterId: BuiltValueNullFieldError.checkNotNull(
              chapterId, r'SceneSummary', 'chapterId'),
          heat: heat,
          id: BuiltValueNullFieldError.checkNotNull(id, r'SceneSummary', 'id'),
          ordinal: BuiltValueNullFieldError.checkNotNull(
              ordinal, r'SceneSummary', 'ordinal'),
          revisionId: revisionId,
          stale: stale,
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'SceneSummary', 'version'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
