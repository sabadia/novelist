// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repair_brief.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RepairBrief extends RepairBrief {
  @override
  final BuiltList<String> changes;
  @override
  final String? headRevisionId;
  @override
  final Task? repair;
  @override
  final String sceneId;
  @override
  final bool stale;

  factory _$RepairBrief([void Function(RepairBriefBuilder)? updates]) =>
      (RepairBriefBuilder()..update(updates))._build();

  _$RepairBrief._(
      {required this.changes,
      this.headRevisionId,
      this.repair,
      required this.sceneId,
      required this.stale})
      : super._();
  @override
  RepairBrief rebuild(void Function(RepairBriefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RepairBriefBuilder toBuilder() => RepairBriefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RepairBrief &&
        changes == other.changes &&
        headRevisionId == other.headRevisionId &&
        repair == other.repair &&
        sceneId == other.sceneId &&
        stale == other.stale;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, changes.hashCode);
    _$hash = $jc(_$hash, headRevisionId.hashCode);
    _$hash = $jc(_$hash, repair.hashCode);
    _$hash = $jc(_$hash, sceneId.hashCode);
    _$hash = $jc(_$hash, stale.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RepairBrief')
          ..add('changes', changes)
          ..add('headRevisionId', headRevisionId)
          ..add('repair', repair)
          ..add('sceneId', sceneId)
          ..add('stale', stale))
        .toString();
  }
}

class RepairBriefBuilder implements Builder<RepairBrief, RepairBriefBuilder> {
  _$RepairBrief? _$v;

  ListBuilder<String>? _changes;
  ListBuilder<String> get changes => _$this._changes ??= ListBuilder<String>();
  set changes(ListBuilder<String>? changes) => _$this._changes = changes;

  String? _headRevisionId;
  String? get headRevisionId => _$this._headRevisionId;
  set headRevisionId(String? headRevisionId) =>
      _$this._headRevisionId = headRevisionId;

  TaskBuilder? _repair;
  TaskBuilder get repair => _$this._repair ??= TaskBuilder();
  set repair(TaskBuilder? repair) => _$this._repair = repair;

  String? _sceneId;
  String? get sceneId => _$this._sceneId;
  set sceneId(String? sceneId) => _$this._sceneId = sceneId;

  bool? _stale;
  bool? get stale => _$this._stale;
  set stale(bool? stale) => _$this._stale = stale;

  RepairBriefBuilder() {
    RepairBrief._defaults(this);
  }

  RepairBriefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _changes = $v.changes.toBuilder();
      _headRevisionId = $v.headRevisionId;
      _repair = $v.repair?.toBuilder();
      _sceneId = $v.sceneId;
      _stale = $v.stale;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RepairBrief other) {
    _$v = other as _$RepairBrief;
  }

  @override
  void update(void Function(RepairBriefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RepairBrief build() => _build();

  _$RepairBrief _build() {
    _$RepairBrief _$result;
    try {
      _$result = _$v ??
          _$RepairBrief._(
            changes: changes.build(),
            headRevisionId: headRevisionId,
            repair: _repair?.build(),
            sceneId: BuiltValueNullFieldError.checkNotNull(
                sceneId, r'RepairBrief', 'sceneId'),
            stale: BuiltValueNullFieldError.checkNotNull(
                stale, r'RepairBrief', 'stale'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'changes';
        changes.build();

        _$failedField = 'repair';
        _repair?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RepairBrief', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
