// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submission.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Submission extends Submission {
  @override
  final BuiltList<Claim>? claims;
  @override
  final SceneDelta? delta;
  @override
  final BuiltList<Finding>? findings;
  @override
  final String? prose;
  @override
  final BuiltList<Finding>? suspicionFindings;

  factory _$Submission([void Function(SubmissionBuilder)? updates]) =>
      (SubmissionBuilder()..update(updates))._build();

  _$Submission._(
      {this.claims,
      this.delta,
      this.findings,
      this.prose,
      this.suspicionFindings})
      : super._();
  @override
  Submission rebuild(void Function(SubmissionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SubmissionBuilder toBuilder() => SubmissionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Submission &&
        claims == other.claims &&
        delta == other.delta &&
        findings == other.findings &&
        prose == other.prose &&
        suspicionFindings == other.suspicionFindings;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, claims.hashCode);
    _$hash = $jc(_$hash, delta.hashCode);
    _$hash = $jc(_$hash, findings.hashCode);
    _$hash = $jc(_$hash, prose.hashCode);
    _$hash = $jc(_$hash, suspicionFindings.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Submission')
          ..add('claims', claims)
          ..add('delta', delta)
          ..add('findings', findings)
          ..add('prose', prose)
          ..add('suspicionFindings', suspicionFindings))
        .toString();
  }
}

class SubmissionBuilder implements Builder<Submission, SubmissionBuilder> {
  _$Submission? _$v;

  ListBuilder<Claim>? _claims;
  ListBuilder<Claim> get claims => _$this._claims ??= ListBuilder<Claim>();
  set claims(ListBuilder<Claim>? claims) => _$this._claims = claims;

  SceneDeltaBuilder? _delta;
  SceneDeltaBuilder get delta => _$this._delta ??= SceneDeltaBuilder();
  set delta(SceneDeltaBuilder? delta) => _$this._delta = delta;

  ListBuilder<Finding>? _findings;
  ListBuilder<Finding> get findings =>
      _$this._findings ??= ListBuilder<Finding>();
  set findings(ListBuilder<Finding>? findings) => _$this._findings = findings;

  String? _prose;
  String? get prose => _$this._prose;
  set prose(String? prose) => _$this._prose = prose;

  ListBuilder<Finding>? _suspicionFindings;
  ListBuilder<Finding> get suspicionFindings =>
      _$this._suspicionFindings ??= ListBuilder<Finding>();
  set suspicionFindings(ListBuilder<Finding>? suspicionFindings) =>
      _$this._suspicionFindings = suspicionFindings;

  SubmissionBuilder() {
    Submission._defaults(this);
  }

  SubmissionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _claims = $v.claims?.toBuilder();
      _delta = $v.delta?.toBuilder();
      _findings = $v.findings?.toBuilder();
      _prose = $v.prose;
      _suspicionFindings = $v.suspicionFindings?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Submission other) {
    _$v = other as _$Submission;
  }

  @override
  void update(void Function(SubmissionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Submission build() => _build();

  _$Submission _build() {
    _$Submission _$result;
    try {
      _$result = _$v ??
          _$Submission._(
            claims: _claims?.build(),
            delta: _delta?.build(),
            findings: _findings?.build(),
            prose: prose,
            suspicionFindings: _suspicionFindings?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'claims';
        _claims?.build();
        _$failedField = 'delta';
        _delta?.build();
        _$failedField = 'findings';
        _findings?.build();

        _$failedField = 'suspicionFindings';
        _suspicionFindings?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Submission', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
