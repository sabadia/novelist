// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scene_delta.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SceneDelta extends SceneDelta {
  @override
  final BuiltList<Appearance>? appearances;
  @override
  final BuiltList<Disclosure>? disclosures;
  @override
  final bool? flashback;
  @override
  final String? location;
  @override
  final int ordinal;
  @override
  final int? storyTime;
  @override
  final BuiltList<Use>? uses;

  factory _$SceneDelta([void Function(SceneDeltaBuilder)? updates]) =>
      (SceneDeltaBuilder()..update(updates))._build();

  _$SceneDelta._(
      {this.appearances,
      this.disclosures,
      this.flashback,
      this.location,
      required this.ordinal,
      this.storyTime,
      this.uses})
      : super._();
  @override
  SceneDelta rebuild(void Function(SceneDeltaBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SceneDeltaBuilder toBuilder() => SceneDeltaBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SceneDelta &&
        appearances == other.appearances &&
        disclosures == other.disclosures &&
        flashback == other.flashback &&
        location == other.location &&
        ordinal == other.ordinal &&
        storyTime == other.storyTime &&
        uses == other.uses;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, appearances.hashCode);
    _$hash = $jc(_$hash, disclosures.hashCode);
    _$hash = $jc(_$hash, flashback.hashCode);
    _$hash = $jc(_$hash, location.hashCode);
    _$hash = $jc(_$hash, ordinal.hashCode);
    _$hash = $jc(_$hash, storyTime.hashCode);
    _$hash = $jc(_$hash, uses.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SceneDelta')
          ..add('appearances', appearances)
          ..add('disclosures', disclosures)
          ..add('flashback', flashback)
          ..add('location', location)
          ..add('ordinal', ordinal)
          ..add('storyTime', storyTime)
          ..add('uses', uses))
        .toString();
  }
}

class SceneDeltaBuilder implements Builder<SceneDelta, SceneDeltaBuilder> {
  _$SceneDelta? _$v;

  ListBuilder<Appearance>? _appearances;
  ListBuilder<Appearance> get appearances =>
      _$this._appearances ??= ListBuilder<Appearance>();
  set appearances(ListBuilder<Appearance>? appearances) =>
      _$this._appearances = appearances;

  ListBuilder<Disclosure>? _disclosures;
  ListBuilder<Disclosure> get disclosures =>
      _$this._disclosures ??= ListBuilder<Disclosure>();
  set disclosures(ListBuilder<Disclosure>? disclosures) =>
      _$this._disclosures = disclosures;

  bool? _flashback;
  bool? get flashback => _$this._flashback;
  set flashback(bool? flashback) => _$this._flashback = flashback;

  String? _location;
  String? get location => _$this._location;
  set location(String? location) => _$this._location = location;

  int? _ordinal;
  int? get ordinal => _$this._ordinal;
  set ordinal(int? ordinal) => _$this._ordinal = ordinal;

  int? _storyTime;
  int? get storyTime => _$this._storyTime;
  set storyTime(int? storyTime) => _$this._storyTime = storyTime;

  ListBuilder<Use>? _uses;
  ListBuilder<Use> get uses => _$this._uses ??= ListBuilder<Use>();
  set uses(ListBuilder<Use>? uses) => _$this._uses = uses;

  SceneDeltaBuilder() {
    SceneDelta._defaults(this);
  }

  SceneDeltaBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _appearances = $v.appearances?.toBuilder();
      _disclosures = $v.disclosures?.toBuilder();
      _flashback = $v.flashback;
      _location = $v.location;
      _ordinal = $v.ordinal;
      _storyTime = $v.storyTime;
      _uses = $v.uses?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SceneDelta other) {
    _$v = other as _$SceneDelta;
  }

  @override
  void update(void Function(SceneDeltaBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SceneDelta build() => _build();

  _$SceneDelta _build() {
    _$SceneDelta _$result;
    try {
      _$result = _$v ??
          _$SceneDelta._(
            appearances: _appearances?.build(),
            disclosures: _disclosures?.build(),
            flashback: flashback,
            location: location,
            ordinal: BuiltValueNullFieldError.checkNotNull(
                ordinal, r'SceneDelta', 'ordinal'),
            storyTime: storyTime,
            uses: _uses?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'appearances';
        _appearances?.build();
        _$failedField = 'disclosures';
        _disclosures?.build();

        _$failedField = 'uses';
        _uses?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SceneDelta', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
