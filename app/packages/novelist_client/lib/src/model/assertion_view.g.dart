// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assertion_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssertionView extends AssertionView {
  @override
  final BuiltList<EvidenceView> evidence;
  @override
  final String id;
  @override
  final AssertionKind kind;
  @override
  final BuiltList<String>? knownTo;
  @override
  final String? objectEntity;
  @override
  final String? objectName;
  @override
  final String? objectValue;
  @override
  final Origin origin;
  @override
  final int position;
  @override
  final String predicate;
  @override
  final AssertionStatus status;
  @override
  final int? storyTime;
  @override
  final String subject;
  @override
  final String? subjectName;
  @override
  final int validFrom;
  @override
  final int? validTo;

  factory _$AssertionView([void Function(AssertionViewBuilder)? updates]) =>
      (AssertionViewBuilder()..update(updates))._build();

  _$AssertionView._(
      {required this.evidence,
      required this.id,
      required this.kind,
      this.knownTo,
      this.objectEntity,
      this.objectName,
      this.objectValue,
      required this.origin,
      required this.position,
      required this.predicate,
      required this.status,
      this.storyTime,
      required this.subject,
      this.subjectName,
      required this.validFrom,
      this.validTo})
      : super._();
  @override
  AssertionView rebuild(void Function(AssertionViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssertionViewBuilder toBuilder() => AssertionViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssertionView &&
        evidence == other.evidence &&
        id == other.id &&
        kind == other.kind &&
        knownTo == other.knownTo &&
        objectEntity == other.objectEntity &&
        objectName == other.objectName &&
        objectValue == other.objectValue &&
        origin == other.origin &&
        position == other.position &&
        predicate == other.predicate &&
        status == other.status &&
        storyTime == other.storyTime &&
        subject == other.subject &&
        subjectName == other.subjectName &&
        validFrom == other.validFrom &&
        validTo == other.validTo;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, evidence.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, knownTo.hashCode);
    _$hash = $jc(_$hash, objectEntity.hashCode);
    _$hash = $jc(_$hash, objectName.hashCode);
    _$hash = $jc(_$hash, objectValue.hashCode);
    _$hash = $jc(_$hash, origin.hashCode);
    _$hash = $jc(_$hash, position.hashCode);
    _$hash = $jc(_$hash, predicate.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, storyTime.hashCode);
    _$hash = $jc(_$hash, subject.hashCode);
    _$hash = $jc(_$hash, subjectName.hashCode);
    _$hash = $jc(_$hash, validFrom.hashCode);
    _$hash = $jc(_$hash, validTo.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssertionView')
          ..add('evidence', evidence)
          ..add('id', id)
          ..add('kind', kind)
          ..add('knownTo', knownTo)
          ..add('objectEntity', objectEntity)
          ..add('objectName', objectName)
          ..add('objectValue', objectValue)
          ..add('origin', origin)
          ..add('position', position)
          ..add('predicate', predicate)
          ..add('status', status)
          ..add('storyTime', storyTime)
          ..add('subject', subject)
          ..add('subjectName', subjectName)
          ..add('validFrom', validFrom)
          ..add('validTo', validTo))
        .toString();
  }
}

class AssertionViewBuilder
    implements Builder<AssertionView, AssertionViewBuilder> {
  _$AssertionView? _$v;

  ListBuilder<EvidenceView>? _evidence;
  ListBuilder<EvidenceView> get evidence =>
      _$this._evidence ??= ListBuilder<EvidenceView>();
  set evidence(ListBuilder<EvidenceView>? evidence) =>
      _$this._evidence = evidence;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  AssertionKind? _kind;
  AssertionKind? get kind => _$this._kind;
  set kind(AssertionKind? kind) => _$this._kind = kind;

  ListBuilder<String>? _knownTo;
  ListBuilder<String> get knownTo => _$this._knownTo ??= ListBuilder<String>();
  set knownTo(ListBuilder<String>? knownTo) => _$this._knownTo = knownTo;

  String? _objectEntity;
  String? get objectEntity => _$this._objectEntity;
  set objectEntity(String? objectEntity) => _$this._objectEntity = objectEntity;

  String? _objectName;
  String? get objectName => _$this._objectName;
  set objectName(String? objectName) => _$this._objectName = objectName;

  String? _objectValue;
  String? get objectValue => _$this._objectValue;
  set objectValue(String? objectValue) => _$this._objectValue = objectValue;

  Origin? _origin;
  Origin? get origin => _$this._origin;
  set origin(Origin? origin) => _$this._origin = origin;

  int? _position;
  int? get position => _$this._position;
  set position(int? position) => _$this._position = position;

  String? _predicate;
  String? get predicate => _$this._predicate;
  set predicate(String? predicate) => _$this._predicate = predicate;

  AssertionStatus? _status;
  AssertionStatus? get status => _$this._status;
  set status(AssertionStatus? status) => _$this._status = status;

  int? _storyTime;
  int? get storyTime => _$this._storyTime;
  set storyTime(int? storyTime) => _$this._storyTime = storyTime;

  String? _subject;
  String? get subject => _$this._subject;
  set subject(String? subject) => _$this._subject = subject;

  String? _subjectName;
  String? get subjectName => _$this._subjectName;
  set subjectName(String? subjectName) => _$this._subjectName = subjectName;

  int? _validFrom;
  int? get validFrom => _$this._validFrom;
  set validFrom(int? validFrom) => _$this._validFrom = validFrom;

  int? _validTo;
  int? get validTo => _$this._validTo;
  set validTo(int? validTo) => _$this._validTo = validTo;

  AssertionViewBuilder() {
    AssertionView._defaults(this);
  }

  AssertionViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _evidence = $v.evidence.toBuilder();
      _id = $v.id;
      _kind = $v.kind;
      _knownTo = $v.knownTo?.toBuilder();
      _objectEntity = $v.objectEntity;
      _objectName = $v.objectName;
      _objectValue = $v.objectValue;
      _origin = $v.origin;
      _position = $v.position;
      _predicate = $v.predicate;
      _status = $v.status;
      _storyTime = $v.storyTime;
      _subject = $v.subject;
      _subjectName = $v.subjectName;
      _validFrom = $v.validFrom;
      _validTo = $v.validTo;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssertionView other) {
    _$v = other as _$AssertionView;
  }

  @override
  void update(void Function(AssertionViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssertionView build() => _build();

  _$AssertionView _build() {
    _$AssertionView _$result;
    try {
      _$result = _$v ??
          _$AssertionView._(
            evidence: evidence.build(),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'AssertionView', 'id'),
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'AssertionView', 'kind'),
            knownTo: _knownTo?.build(),
            objectEntity: objectEntity,
            objectName: objectName,
            objectValue: objectValue,
            origin: BuiltValueNullFieldError.checkNotNull(
                origin, r'AssertionView', 'origin'),
            position: BuiltValueNullFieldError.checkNotNull(
                position, r'AssertionView', 'position'),
            predicate: BuiltValueNullFieldError.checkNotNull(
                predicate, r'AssertionView', 'predicate'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'AssertionView', 'status'),
            storyTime: storyTime,
            subject: BuiltValueNullFieldError.checkNotNull(
                subject, r'AssertionView', 'subject'),
            subjectName: subjectName,
            validFrom: BuiltValueNullFieldError.checkNotNull(
                validFrom, r'AssertionView', 'validFrom'),
            validTo: validTo,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'evidence';
        evidence.build();

        _$failedField = 'knownTo';
        _knownTo?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AssertionView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
