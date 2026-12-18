// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scene_submission.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SceneSubmission extends SceneSubmission {
  @override
  final BuiltList<Claim>? claims;
  @override
  final SceneDelta? delta;
  @override
  final BuiltList<ReviewFinding>? findings;
  @override
  final String? prose;
  @override
  final BuiltList<ReviewFinding>? suspicionFindings;

  factory _$SceneSubmission([void Function(SceneSubmissionBuilder)? updates]) =>
      (SceneSubmissionBuilder()..update(updates))._build();

  _$SceneSubmission._(
      {this.claims,
      this.delta,
      this.findings,
      this.prose,
      this.suspicionFindings})
      : super._();
  @override
  SceneSubmission rebuild(void Function(SceneSubmissionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SceneSubmissionBuilder toBuilder() => SceneSubmissionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SceneSubmission &&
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
    return (newBuiltValueToStringHelper(r'SceneSubmission')
          ..add('claims', claims)
          ..add('delta', delta)
          ..add('findings', findings)
          ..add('prose', prose)
          ..add('suspicionFindings', suspicionFindings))
        .toString();
  }
}

class SceneSubmissionBuilder
    implements Builder<SceneSubmission, SceneSubmissionBuilder> {
  _$SceneSubmission? _$v;

  ListBuilder<Claim>? _claims;
  ListBuilder<Claim> get claims => _$this._claims ??= ListBuilder<Claim>();
  set claims(ListBuilder<Claim>? claims) => _$this._claims = claims;

  SceneDeltaBuilder? _delta;
  SceneDeltaBuilder get delta => _$this._delta ??= SceneDeltaBuilder();
  set delta(SceneDeltaBuilder? delta) => _$this._delta = delta;

  ListBuilder<ReviewFinding>? _findings;
  ListBuilder<ReviewFinding> get findings =>
      _$this._findings ??= ListBuilder<ReviewFinding>();
  set findings(ListBuilder<ReviewFinding>? findings) =>
      _$this._findings = findings;

  String? _prose;
  String? get prose => _$this._prose;
  set prose(String? prose) => _$this._prose = prose;

  ListBuilder<ReviewFinding>? _suspicionFindings;
  ListBuilder<ReviewFinding> get suspicionFindings =>
      _$this._suspicionFindings ??= ListBuilder<ReviewFinding>();
  set suspicionFindings(ListBuilder<ReviewFinding>? suspicionFindings) =>
      _$this._suspicionFindings = suspicionFindings;

  SceneSubmissionBuilder() {
    SceneSubmission._defaults(this);
  }

  SceneSubmissionBuilder get _$this {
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
  void replace(SceneSubmission other) {
    _$v = other as _$SceneSubmission;
  }

  @override
  void update(void Function(SceneSubmissionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SceneSubmission build() => _build();

  _$SceneSubmission _build() {
    _$SceneSubmission _$result;
    try {
      _$result = _$v ??
          _$SceneSubmission._(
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
            r'SceneSubmission', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
