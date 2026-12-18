// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Report extends Report {
  @override
  final BuiltList<Violation> advisory;
  @override
  final BuiltList<Violation> blocking;
  @override
  final int claimsDropped;
  @override
  final int claimsFound;
  @override
  final bool classifierOnCommit;
  @override
  final BuiltList<String> draftProblems;
  @override
  final Task extract;
  @override
  final BuiltList<String> floorCodes;
  @override
  final int ordinal;
  @override
  final BuiltList<String> problems;
  @override
  final bool reading;
  @override
  final bool ready;
  @override
  final Task? repair;
  @override
  final BuiltList<Task> reviews;
  @override
  final String sceneId;
  @override
  final Task? suspicionReview;
  @override
  final int unresolved;
  @override
  final int words;

  factory _$Report([void Function(ReportBuilder)? updates]) =>
      (ReportBuilder()..update(updates))._build();

  _$Report._(
      {required this.advisory,
      required this.blocking,
      required this.claimsDropped,
      required this.claimsFound,
      required this.classifierOnCommit,
      required this.draftProblems,
      required this.extract,
      required this.floorCodes,
      required this.ordinal,
      required this.problems,
      required this.reading,
      required this.ready,
      this.repair,
      required this.reviews,
      required this.sceneId,
      this.suspicionReview,
      required this.unresolved,
      required this.words})
      : super._();
  @override
  Report rebuild(void Function(ReportBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReportBuilder toBuilder() => ReportBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Report &&
        advisory == other.advisory &&
        blocking == other.blocking &&
        claimsDropped == other.claimsDropped &&
        claimsFound == other.claimsFound &&
        classifierOnCommit == other.classifierOnCommit &&
        draftProblems == other.draftProblems &&
        extract == other.extract &&
        floorCodes == other.floorCodes &&
        ordinal == other.ordinal &&
        problems == other.problems &&
        reading == other.reading &&
        ready == other.ready &&
        repair == other.repair &&
        reviews == other.reviews &&
        sceneId == other.sceneId &&
        suspicionReview == other.suspicionReview &&
        unresolved == other.unresolved &&
        words == other.words;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, advisory.hashCode);
    _$hash = $jc(_$hash, blocking.hashCode);
    _$hash = $jc(_$hash, claimsDropped.hashCode);
    _$hash = $jc(_$hash, claimsFound.hashCode);
    _$hash = $jc(_$hash, classifierOnCommit.hashCode);
    _$hash = $jc(_$hash, draftProblems.hashCode);
    _$hash = $jc(_$hash, extract.hashCode);
    _$hash = $jc(_$hash, floorCodes.hashCode);
    _$hash = $jc(_$hash, ordinal.hashCode);
    _$hash = $jc(_$hash, problems.hashCode);
    _$hash = $jc(_$hash, reading.hashCode);
    _$hash = $jc(_$hash, ready.hashCode);
    _$hash = $jc(_$hash, repair.hashCode);
    _$hash = $jc(_$hash, reviews.hashCode);
    _$hash = $jc(_$hash, sceneId.hashCode);
    _$hash = $jc(_$hash, suspicionReview.hashCode);
    _$hash = $jc(_$hash, unresolved.hashCode);
    _$hash = $jc(_$hash, words.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Report')
          ..add('advisory', advisory)
          ..add('blocking', blocking)
          ..add('claimsDropped', claimsDropped)
          ..add('claimsFound', claimsFound)
          ..add('classifierOnCommit', classifierOnCommit)
          ..add('draftProblems', draftProblems)
          ..add('extract', extract)
          ..add('floorCodes', floorCodes)
          ..add('ordinal', ordinal)
          ..add('problems', problems)
          ..add('reading', reading)
          ..add('ready', ready)
          ..add('repair', repair)
          ..add('reviews', reviews)
          ..add('sceneId', sceneId)
          ..add('suspicionReview', suspicionReview)
          ..add('unresolved', unresolved)
          ..add('words', words))
        .toString();
  }
}

class ReportBuilder implements Builder<Report, ReportBuilder> {
  _$Report? _$v;

  ListBuilder<Violation>? _advisory;
  ListBuilder<Violation> get advisory =>
      _$this._advisory ??= ListBuilder<Violation>();
  set advisory(ListBuilder<Violation>? advisory) => _$this._advisory = advisory;

  ListBuilder<Violation>? _blocking;
  ListBuilder<Violation> get blocking =>
      _$this._blocking ??= ListBuilder<Violation>();
  set blocking(ListBuilder<Violation>? blocking) => _$this._blocking = blocking;

  int? _claimsDropped;
  int? get claimsDropped => _$this._claimsDropped;
  set claimsDropped(int? claimsDropped) =>
      _$this._claimsDropped = claimsDropped;

  int? _claimsFound;
  int? get claimsFound => _$this._claimsFound;
  set claimsFound(int? claimsFound) => _$this._claimsFound = claimsFound;

  bool? _classifierOnCommit;
  bool? get classifierOnCommit => _$this._classifierOnCommit;
  set classifierOnCommit(bool? classifierOnCommit) =>
      _$this._classifierOnCommit = classifierOnCommit;

  ListBuilder<String>? _draftProblems;
  ListBuilder<String> get draftProblems =>
      _$this._draftProblems ??= ListBuilder<String>();
  set draftProblems(ListBuilder<String>? draftProblems) =>
      _$this._draftProblems = draftProblems;

  TaskBuilder? _extract;
  TaskBuilder get extract => _$this._extract ??= TaskBuilder();
  set extract(TaskBuilder? extract) => _$this._extract = extract;

  ListBuilder<String>? _floorCodes;
  ListBuilder<String> get floorCodes =>
      _$this._floorCodes ??= ListBuilder<String>();
  set floorCodes(ListBuilder<String>? floorCodes) =>
      _$this._floorCodes = floorCodes;

  int? _ordinal;
  int? get ordinal => _$this._ordinal;
  set ordinal(int? ordinal) => _$this._ordinal = ordinal;

  ListBuilder<String>? _problems;
  ListBuilder<String> get problems =>
      _$this._problems ??= ListBuilder<String>();
  set problems(ListBuilder<String>? problems) => _$this._problems = problems;

  bool? _reading;
  bool? get reading => _$this._reading;
  set reading(bool? reading) => _$this._reading = reading;

  bool? _ready;
  bool? get ready => _$this._ready;
  set ready(bool? ready) => _$this._ready = ready;

  TaskBuilder? _repair;
  TaskBuilder get repair => _$this._repair ??= TaskBuilder();
  set repair(TaskBuilder? repair) => _$this._repair = repair;

  ListBuilder<Task>? _reviews;
  ListBuilder<Task> get reviews => _$this._reviews ??= ListBuilder<Task>();
  set reviews(ListBuilder<Task>? reviews) => _$this._reviews = reviews;

  String? _sceneId;
  String? get sceneId => _$this._sceneId;
  set sceneId(String? sceneId) => _$this._sceneId = sceneId;

  TaskBuilder? _suspicionReview;
  TaskBuilder get suspicionReview => _$this._suspicionReview ??= TaskBuilder();
  set suspicionReview(TaskBuilder? suspicionReview) =>
      _$this._suspicionReview = suspicionReview;

  int? _unresolved;
  int? get unresolved => _$this._unresolved;
  set unresolved(int? unresolved) => _$this._unresolved = unresolved;

  int? _words;
  int? get words => _$this._words;
  set words(int? words) => _$this._words = words;

  ReportBuilder() {
    Report._defaults(this);
  }

  ReportBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _advisory = $v.advisory.toBuilder();
      _blocking = $v.blocking.toBuilder();
      _claimsDropped = $v.claimsDropped;
      _claimsFound = $v.claimsFound;
      _classifierOnCommit = $v.classifierOnCommit;
      _draftProblems = $v.draftProblems.toBuilder();
      _extract = $v.extract.toBuilder();
      _floorCodes = $v.floorCodes.toBuilder();
      _ordinal = $v.ordinal;
      _problems = $v.problems.toBuilder();
      _reading = $v.reading;
      _ready = $v.ready;
      _repair = $v.repair?.toBuilder();
      _reviews = $v.reviews.toBuilder();
      _sceneId = $v.sceneId;
      _suspicionReview = $v.suspicionReview?.toBuilder();
      _unresolved = $v.unresolved;
      _words = $v.words;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Report other) {
    _$v = other as _$Report;
  }

  @override
  void update(void Function(ReportBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Report build() => _build();

  _$Report _build() {
    _$Report _$result;
    try {
      _$result = _$v ??
          _$Report._(
            advisory: advisory.build(),
            blocking: blocking.build(),
            claimsDropped: BuiltValueNullFieldError.checkNotNull(
                claimsDropped, r'Report', 'claimsDropped'),
            claimsFound: BuiltValueNullFieldError.checkNotNull(
                claimsFound, r'Report', 'claimsFound'),
            classifierOnCommit: BuiltValueNullFieldError.checkNotNull(
                classifierOnCommit, r'Report', 'classifierOnCommit'),
            draftProblems: draftProblems.build(),
            extract: extract.build(),
            floorCodes: floorCodes.build(),
            ordinal: BuiltValueNullFieldError.checkNotNull(
                ordinal, r'Report', 'ordinal'),
            problems: problems.build(),
            reading: BuiltValueNullFieldError.checkNotNull(
                reading, r'Report', 'reading'),
            ready: BuiltValueNullFieldError.checkNotNull(
                ready, r'Report', 'ready'),
            repair: _repair?.build(),
            reviews: reviews.build(),
            sceneId: BuiltValueNullFieldError.checkNotNull(
                sceneId, r'Report', 'sceneId'),
            suspicionReview: _suspicionReview?.build(),
            unresolved: BuiltValueNullFieldError.checkNotNull(
                unresolved, r'Report', 'unresolved'),
            words: BuiltValueNullFieldError.checkNotNull(
                words, r'Report', 'words'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'advisory';
        advisory.build();
        _$failedField = 'blocking';
        blocking.build();

        _$failedField = 'draftProblems';
        draftProblems.build();
        _$failedField = 'extract';
        extract.build();
        _$failedField = 'floorCodes';
        floorCodes.build();

        _$failedField = 'problems';
        problems.build();

        _$failedField = 'repair';
        _repair?.build();
        _$failedField = 'reviews';
        reviews.build();

        _$failedField = 'suspicionReview';
        _suspicionReview?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Report', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
