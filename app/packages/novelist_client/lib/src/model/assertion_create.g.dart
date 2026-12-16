// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assertion_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssertionCreate extends AssertionCreate {
  @override
  final AssertionKind? kind;
  @override
  final BuiltList<String>? knownTo;
  @override
  final String? objectEntity;
  @override
  final String? objectValue;
  @override
  final String predicate;
  @override
  final int? storyTime;
  @override
  final String subject;
  @override
  final int? validFrom;
  @override
  final int? validTo;

  factory _$AssertionCreate([void Function(AssertionCreateBuilder)? updates]) =>
      (AssertionCreateBuilder()..update(updates))._build();

  _$AssertionCreate._(
      {this.kind,
      this.knownTo,
      this.objectEntity,
      this.objectValue,
      required this.predicate,
      this.storyTime,
      required this.subject,
      this.validFrom,
      this.validTo})
      : super._();
  @override
  AssertionCreate rebuild(void Function(AssertionCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssertionCreateBuilder toBuilder() => AssertionCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssertionCreate &&
        kind == other.kind &&
        knownTo == other.knownTo &&
        objectEntity == other.objectEntity &&
        objectValue == other.objectValue &&
        predicate == other.predicate &&
        storyTime == other.storyTime &&
        subject == other.subject &&
        validFrom == other.validFrom &&
        validTo == other.validTo;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, knownTo.hashCode);
    _$hash = $jc(_$hash, objectEntity.hashCode);
    _$hash = $jc(_$hash, objectValue.hashCode);
    _$hash = $jc(_$hash, predicate.hashCode);
    _$hash = $jc(_$hash, storyTime.hashCode);
    _$hash = $jc(_$hash, subject.hashCode);
    _$hash = $jc(_$hash, validFrom.hashCode);
    _$hash = $jc(_$hash, validTo.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssertionCreate')
          ..add('kind', kind)
          ..add('knownTo', knownTo)
          ..add('objectEntity', objectEntity)
          ..add('objectValue', objectValue)
          ..add('predicate', predicate)
          ..add('storyTime', storyTime)
          ..add('subject', subject)
          ..add('validFrom', validFrom)
          ..add('validTo', validTo))
        .toString();
  }
}

class AssertionCreateBuilder
    implements Builder<AssertionCreate, AssertionCreateBuilder> {
  _$AssertionCreate? _$v;

  AssertionKind? _kind;
  AssertionKind? get kind => _$this._kind;
  set kind(AssertionKind? kind) => _$this._kind = kind;

  ListBuilder<String>? _knownTo;
  ListBuilder<String> get knownTo => _$this._knownTo ??= ListBuilder<String>();
  set knownTo(ListBuilder<String>? knownTo) => _$this._knownTo = knownTo;

  String? _objectEntity;
  String? get objectEntity => _$this._objectEntity;
  set objectEntity(String? objectEntity) => _$this._objectEntity = objectEntity;

  String? _objectValue;
  String? get objectValue => _$this._objectValue;
  set objectValue(String? objectValue) => _$this._objectValue = objectValue;

  String? _predicate;
  String? get predicate => _$this._predicate;
  set predicate(String? predicate) => _$this._predicate = predicate;

  int? _storyTime;
  int? get storyTime => _$this._storyTime;
  set storyTime(int? storyTime) => _$this._storyTime = storyTime;

  String? _subject;
  String? get subject => _$this._subject;
  set subject(String? subject) => _$this._subject = subject;

  int? _validFrom;
  int? get validFrom => _$this._validFrom;
  set validFrom(int? validFrom) => _$this._validFrom = validFrom;

  int? _validTo;
  int? get validTo => _$this._validTo;
  set validTo(int? validTo) => _$this._validTo = validTo;

  AssertionCreateBuilder() {
    AssertionCreate._defaults(this);
  }

  AssertionCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _knownTo = $v.knownTo?.toBuilder();
      _objectEntity = $v.objectEntity;
      _objectValue = $v.objectValue;
      _predicate = $v.predicate;
      _storyTime = $v.storyTime;
      _subject = $v.subject;
      _validFrom = $v.validFrom;
      _validTo = $v.validTo;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssertionCreate other) {
    _$v = other as _$AssertionCreate;
  }

  @override
  void update(void Function(AssertionCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssertionCreate build() => _build();

  _$AssertionCreate _build() {
    _$AssertionCreate _$result;
    try {
      _$result = _$v ??
          _$AssertionCreate._(
            kind: kind,
            knownTo: _knownTo?.build(),
            objectEntity: objectEntity,
            objectValue: objectValue,
            predicate: BuiltValueNullFieldError.checkNotNull(
                predicate, r'AssertionCreate', 'predicate'),
            storyTime: storyTime,
            subject: BuiltValueNullFieldError.checkNotNull(
                subject, r'AssertionCreate', 'subject'),
            validFrom: validFrom,
            validTo: validTo,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'knownTo';
        _knownTo?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AssertionCreate', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
