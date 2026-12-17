// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'validation_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ValidationView extends ValidationView {
  @override
  final BuiltList<IssueView> issues;
  @override
  final bool ok;

  factory _$ValidationView([void Function(ValidationViewBuilder)? updates]) =>
      (ValidationViewBuilder()..update(updates))._build();

  _$ValidationView._({required this.issues, required this.ok}) : super._();
  @override
  ValidationView rebuild(void Function(ValidationViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ValidationViewBuilder toBuilder() => ValidationViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ValidationView && issues == other.issues && ok == other.ok;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, issues.hashCode);
    _$hash = $jc(_$hash, ok.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ValidationView')
          ..add('issues', issues)
          ..add('ok', ok))
        .toString();
  }
}

class ValidationViewBuilder
    implements Builder<ValidationView, ValidationViewBuilder> {
  _$ValidationView? _$v;

  ListBuilder<IssueView>? _issues;
  ListBuilder<IssueView> get issues =>
      _$this._issues ??= ListBuilder<IssueView>();
  set issues(ListBuilder<IssueView>? issues) => _$this._issues = issues;

  bool? _ok;
  bool? get ok => _$this._ok;
  set ok(bool? ok) => _$this._ok = ok;

  ValidationViewBuilder() {
    ValidationView._defaults(this);
  }

  ValidationViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _issues = $v.issues.toBuilder();
      _ok = $v.ok;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ValidationView other) {
    _$v = other as _$ValidationView;
  }

  @override
  void update(void Function(ValidationViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ValidationView build() => _build();

  _$ValidationView _build() {
    _$ValidationView _$result;
    try {
      _$result = _$v ??
          _$ValidationView._(
            issues: issues.build(),
            ok: BuiltValueNullFieldError.checkNotNull(
                ok, r'ValidationView', 'ok'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'issues';
        issues.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ValidationView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
