// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'claim.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Claim extends Claim {
  @override
  final BuiltList<String>? knownTo;
  @override
  final String? objectEntity;
  @override
  final String? objectValue;
  @override
  final String predicate;
  @override
  final String quote;
  @override
  final String subject;

  factory _$Claim([void Function(ClaimBuilder)? updates]) =>
      (ClaimBuilder()..update(updates))._build();

  _$Claim._(
      {this.knownTo,
      this.objectEntity,
      this.objectValue,
      required this.predicate,
      required this.quote,
      required this.subject})
      : super._();
  @override
  Claim rebuild(void Function(ClaimBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ClaimBuilder toBuilder() => ClaimBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Claim &&
        knownTo == other.knownTo &&
        objectEntity == other.objectEntity &&
        objectValue == other.objectValue &&
        predicate == other.predicate &&
        quote == other.quote &&
        subject == other.subject;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, knownTo.hashCode);
    _$hash = $jc(_$hash, objectEntity.hashCode);
    _$hash = $jc(_$hash, objectValue.hashCode);
    _$hash = $jc(_$hash, predicate.hashCode);
    _$hash = $jc(_$hash, quote.hashCode);
    _$hash = $jc(_$hash, subject.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Claim')
          ..add('knownTo', knownTo)
          ..add('objectEntity', objectEntity)
          ..add('objectValue', objectValue)
          ..add('predicate', predicate)
          ..add('quote', quote)
          ..add('subject', subject))
        .toString();
  }
}

class ClaimBuilder implements Builder<Claim, ClaimBuilder> {
  _$Claim? _$v;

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

  String? _quote;
  String? get quote => _$this._quote;
  set quote(String? quote) => _$this._quote = quote;

  String? _subject;
  String? get subject => _$this._subject;
  set subject(String? subject) => _$this._subject = subject;

  ClaimBuilder() {
    Claim._defaults(this);
  }

  ClaimBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _knownTo = $v.knownTo?.toBuilder();
      _objectEntity = $v.objectEntity;
      _objectValue = $v.objectValue;
      _predicate = $v.predicate;
      _quote = $v.quote;
      _subject = $v.subject;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Claim other) {
    _$v = other as _$Claim;
  }

  @override
  void update(void Function(ClaimBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Claim build() => _build();

  _$Claim _build() {
    _$Claim _$result;
    try {
      _$result = _$v ??
          _$Claim._(
            knownTo: _knownTo?.build(),
            objectEntity: objectEntity,
            objectValue: objectValue,
            predicate: BuiltValueNullFieldError.checkNotNull(
                predicate, r'Claim', 'predicate'),
            quote:
                BuiltValueNullFieldError.checkNotNull(quote, r'Claim', 'quote'),
            subject: BuiltValueNullFieldError.checkNotNull(
                subject, r'Claim', 'subject'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'knownTo';
        _knownTo?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(r'Claim', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
