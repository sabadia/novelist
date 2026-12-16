// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stale_scene_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StaleSceneView extends StaleSceneView {
  @override
  final BuiltList<CauseView> causedBy;
  @override
  final String chapterId;
  @override
  final int ordinal;
  @override
  final BuiltList<ReasonView> reasons;
  @override
  final String sceneId;

  factory _$StaleSceneView([void Function(StaleSceneViewBuilder)? updates]) =>
      (StaleSceneViewBuilder()..update(updates))._build();

  _$StaleSceneView._(
      {required this.causedBy,
      required this.chapterId,
      required this.ordinal,
      required this.reasons,
      required this.sceneId})
      : super._();
  @override
  StaleSceneView rebuild(void Function(StaleSceneViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StaleSceneViewBuilder toBuilder() => StaleSceneViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StaleSceneView &&
        causedBy == other.causedBy &&
        chapterId == other.chapterId &&
        ordinal == other.ordinal &&
        reasons == other.reasons &&
        sceneId == other.sceneId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, causedBy.hashCode);
    _$hash = $jc(_$hash, chapterId.hashCode);
    _$hash = $jc(_$hash, ordinal.hashCode);
    _$hash = $jc(_$hash, reasons.hashCode);
    _$hash = $jc(_$hash, sceneId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StaleSceneView')
          ..add('causedBy', causedBy)
          ..add('chapterId', chapterId)
          ..add('ordinal', ordinal)
          ..add('reasons', reasons)
          ..add('sceneId', sceneId))
        .toString();
  }
}

class StaleSceneViewBuilder
    implements Builder<StaleSceneView, StaleSceneViewBuilder> {
  _$StaleSceneView? _$v;

  ListBuilder<CauseView>? _causedBy;
  ListBuilder<CauseView> get causedBy =>
      _$this._causedBy ??= ListBuilder<CauseView>();
  set causedBy(ListBuilder<CauseView>? causedBy) => _$this._causedBy = causedBy;

  String? _chapterId;
  String? get chapterId => _$this._chapterId;
  set chapterId(String? chapterId) => _$this._chapterId = chapterId;

  int? _ordinal;
  int? get ordinal => _$this._ordinal;
  set ordinal(int? ordinal) => _$this._ordinal = ordinal;

  ListBuilder<ReasonView>? _reasons;
  ListBuilder<ReasonView> get reasons =>
      _$this._reasons ??= ListBuilder<ReasonView>();
  set reasons(ListBuilder<ReasonView>? reasons) => _$this._reasons = reasons;

  String? _sceneId;
  String? get sceneId => _$this._sceneId;
  set sceneId(String? sceneId) => _$this._sceneId = sceneId;

  StaleSceneViewBuilder() {
    StaleSceneView._defaults(this);
  }

  StaleSceneViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _causedBy = $v.causedBy.toBuilder();
      _chapterId = $v.chapterId;
      _ordinal = $v.ordinal;
      _reasons = $v.reasons.toBuilder();
      _sceneId = $v.sceneId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StaleSceneView other) {
    _$v = other as _$StaleSceneView;
  }

  @override
  void update(void Function(StaleSceneViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StaleSceneView build() => _build();

  _$StaleSceneView _build() {
    _$StaleSceneView _$result;
    try {
      _$result = _$v ??
          _$StaleSceneView._(
            causedBy: causedBy.build(),
            chapterId: BuiltValueNullFieldError.checkNotNull(
                chapterId, r'StaleSceneView', 'chapterId'),
            ordinal: BuiltValueNullFieldError.checkNotNull(
                ordinal, r'StaleSceneView', 'ordinal'),
            reasons: reasons.build(),
            sceneId: BuiltValueNullFieldError.checkNotNull(
                sceneId, r'StaleSceneView', 'sceneId'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'causedBy';
        causedBy.build();

        _$failedField = 'reasons';
        reasons.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'StaleSceneView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
