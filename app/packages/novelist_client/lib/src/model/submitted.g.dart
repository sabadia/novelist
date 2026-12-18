// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submitted.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Submitted extends Submitted {
  @override
  final Published published;
  @override
  final Report report;

  factory _$Submitted([void Function(SubmittedBuilder)? updates]) =>
      (SubmittedBuilder()..update(updates))._build();

  _$Submitted._({required this.published, required this.report}) : super._();
  @override
  Submitted rebuild(void Function(SubmittedBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SubmittedBuilder toBuilder() => SubmittedBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Submitted &&
        published == other.published &&
        report == other.report;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, published.hashCode);
    _$hash = $jc(_$hash, report.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Submitted')
          ..add('published', published)
          ..add('report', report))
        .toString();
  }
}

class SubmittedBuilder implements Builder<Submitted, SubmittedBuilder> {
  _$Submitted? _$v;

  PublishedBuilder? _published;
  PublishedBuilder get published => _$this._published ??= PublishedBuilder();
  set published(PublishedBuilder? published) => _$this._published = published;

  ReportBuilder? _report;
  ReportBuilder get report => _$this._report ??= ReportBuilder();
  set report(ReportBuilder? report) => _$this._report = report;

  SubmittedBuilder() {
    Submitted._defaults(this);
  }

  SubmittedBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _published = $v.published.toBuilder();
      _report = $v.report.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Submitted other) {
    _$v = other as _$Submitted;
  }

  @override
  void update(void Function(SubmittedBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Submitted build() => _build();

  _$Submitted _build() {
    _$Submitted _$result;
    try {
      _$result = _$v ??
          _$Submitted._(
            published: published.build(),
            report: report.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'published';
        published.build();
        _$failedField = 'report';
        report.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Submitted', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
