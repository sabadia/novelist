// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fact_spec.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FactSpec extends FactSpec {
  @override
  final BuiltList<String>? knownTo;
  @override
  final String predicate;
  @override
  final String subject;
  @override
  final String value;

  factory _$FactSpec([void Function(FactSpecBuilder)? updates]) =>
      (FactSpecBuilder()..update(updates))._build();

  _$FactSpec._(
      {this.knownTo,
      required this.predicate,
      required this.subject,
      required this.value})
      : super._();
  @override
  FactSpec rebuild(void Function(FactSpecBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FactSpecBuilder toBuilder() => FactSpecBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FactSpec &&
        knownTo == other.knownTo &&
        predicate == other.predicate &&
        subject == other.subject &&
        value == other.value;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, knownTo.hashCode);
    _$hash = $jc(_$hash, predicate.hashCode);
    _$hash = $jc(_$hash, subject.hashCode);
    _$hash = $jc(_$hash, value.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FactSpec')
          ..add('knownTo', knownTo)
          ..add('predicate', predicate)
          ..add('subject', subject)
          ..add('value', value))
        .toString();
  }
}

class FactSpecBuilder implements Builder<FactSpec, FactSpecBuilder> {
  _$FactSpec? _$v;

  ListBuilder<String>? _knownTo;
  ListBuilder<String> get knownTo => _$this._knownTo ??= ListBuilder<String>();
  set knownTo(ListBuilder<String>? knownTo) => _$this._knownTo = knownTo;

  String? _predicate;
  String? get predicate => _$this._predicate;
  set predicate(String? predicate) => _$this._predicate = predicate;

  String? _subject;
  String? get subject => _$this._subject;
  set subject(String? subject) => _$this._subject = subject;

  String? _value;
  String? get value => _$this._value;
  set value(String? value) => _$this._value = value;

  FactSpecBuilder() {
    FactSpec._defaults(this);
  }

  FactSpecBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _knownTo = $v.knownTo?.toBuilder();
      _predicate = $v.predicate;
      _subject = $v.subject;
      _value = $v.value;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FactSpec other) {
    _$v = other as _$FactSpec;
  }

  @override
  void update(void Function(FactSpecBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FactSpec build() => _build();

  _$FactSpec _build() {
    _$FactSpec _$result;
    try {
      _$result = _$v ??
          _$FactSpec._(
            knownTo: _knownTo?.build(),
            predicate: BuiltValueNullFieldError.checkNotNull(
                predicate, r'FactSpec', 'predicate'),
            subject: BuiltValueNullFieldError.checkNotNull(
                subject, r'FactSpec', 'subject'),
            value: BuiltValueNullFieldError.checkNotNull(
                value, r'FactSpec', 'value'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'knownTo';
        _knownTo?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'FactSpec', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
