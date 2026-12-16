// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'setup_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SetupRequest extends SetupRequest {
  @override
  final String brief;
  @override
  final String? budgetUsd;
  @override
  final int? chapters;
  @override
  final bool? gateBible;
  @override
  final bool? gateOutline;
  @override
  final int? scenesPerChapter;

  factory _$SetupRequest([void Function(SetupRequestBuilder)? updates]) =>
      (SetupRequestBuilder()..update(updates))._build();

  _$SetupRequest._(
      {required this.brief,
      this.budgetUsd,
      this.chapters,
      this.gateBible,
      this.gateOutline,
      this.scenesPerChapter})
      : super._();
  @override
  SetupRequest rebuild(void Function(SetupRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SetupRequestBuilder toBuilder() => SetupRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SetupRequest &&
        brief == other.brief &&
        budgetUsd == other.budgetUsd &&
        chapters == other.chapters &&
        gateBible == other.gateBible &&
        gateOutline == other.gateOutline &&
        scenesPerChapter == other.scenesPerChapter;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, brief.hashCode);
    _$hash = $jc(_$hash, budgetUsd.hashCode);
    _$hash = $jc(_$hash, chapters.hashCode);
    _$hash = $jc(_$hash, gateBible.hashCode);
    _$hash = $jc(_$hash, gateOutline.hashCode);
    _$hash = $jc(_$hash, scenesPerChapter.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SetupRequest')
          ..add('brief', brief)
          ..add('budgetUsd', budgetUsd)
          ..add('chapters', chapters)
          ..add('gateBible', gateBible)
          ..add('gateOutline', gateOutline)
          ..add('scenesPerChapter', scenesPerChapter))
        .toString();
  }
}

class SetupRequestBuilder
    implements Builder<SetupRequest, SetupRequestBuilder> {
  _$SetupRequest? _$v;

  String? _brief;
  String? get brief => _$this._brief;
  set brief(String? brief) => _$this._brief = brief;

  String? _budgetUsd;
  String? get budgetUsd => _$this._budgetUsd;
  set budgetUsd(String? budgetUsd) => _$this._budgetUsd = budgetUsd;

  int? _chapters;
  int? get chapters => _$this._chapters;
  set chapters(int? chapters) => _$this._chapters = chapters;

  bool? _gateBible;
  bool? get gateBible => _$this._gateBible;
  set gateBible(bool? gateBible) => _$this._gateBible = gateBible;

  bool? _gateOutline;
  bool? get gateOutline => _$this._gateOutline;
  set gateOutline(bool? gateOutline) => _$this._gateOutline = gateOutline;

  int? _scenesPerChapter;
  int? get scenesPerChapter => _$this._scenesPerChapter;
  set scenesPerChapter(int? scenesPerChapter) =>
      _$this._scenesPerChapter = scenesPerChapter;

  SetupRequestBuilder() {
    SetupRequest._defaults(this);
  }

  SetupRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _brief = $v.brief;
      _budgetUsd = $v.budgetUsd;
      _chapters = $v.chapters;
      _gateBible = $v.gateBible;
      _gateOutline = $v.gateOutline;
      _scenesPerChapter = $v.scenesPerChapter;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SetupRequest other) {
    _$v = other as _$SetupRequest;
  }

  @override
  void update(void Function(SetupRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SetupRequest build() => _build();

  _$SetupRequest _build() {
    final _$result = _$v ??
        _$SetupRequest._(
          brief: BuiltValueNullFieldError.checkNotNull(
              brief, r'SetupRequest', 'brief'),
          budgetUsd: budgetUsd,
          chapters: chapters,
          gateBible: gateBible,
          gateOutline: gateOutline,
          scenesPerChapter: scenesPerChapter,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
