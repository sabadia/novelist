// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'disclosure.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Disclosure extends Disclosure {
  @override
  final String assertionId;
  @override
  final String character;
  @override
  final bool? learnedHere;

  factory _$Disclosure([void Function(DisclosureBuilder)? updates]) =>
      (DisclosureBuilder()..update(updates))._build();

  _$Disclosure._(
      {required this.assertionId, required this.character, this.learnedHere})
      : super._();
  @override
  Disclosure rebuild(void Function(DisclosureBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DisclosureBuilder toBuilder() => DisclosureBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Disclosure &&
        assertionId == other.assertionId &&
        character == other.character &&
        learnedHere == other.learnedHere;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assertionId.hashCode);
    _$hash = $jc(_$hash, character.hashCode);
    _$hash = $jc(_$hash, learnedHere.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Disclosure')
          ..add('assertionId', assertionId)
          ..add('character', character)
          ..add('learnedHere', learnedHere))
        .toString();
  }
}

class DisclosureBuilder implements Builder<Disclosure, DisclosureBuilder> {
  _$Disclosure? _$v;

  String? _assertionId;
  String? get assertionId => _$this._assertionId;
  set assertionId(String? assertionId) => _$this._assertionId = assertionId;

  String? _character;
  String? get character => _$this._character;
  set character(String? character) => _$this._character = character;

  bool? _learnedHere;
  bool? get learnedHere => _$this._learnedHere;
  set learnedHere(bool? learnedHere) => _$this._learnedHere = learnedHere;

  DisclosureBuilder() {
    Disclosure._defaults(this);
  }

  DisclosureBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assertionId = $v.assertionId;
      _character = $v.character;
      _learnedHere = $v.learnedHere;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Disclosure other) {
    _$v = other as _$Disclosure;
  }

  @override
  void update(void Function(DisclosureBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Disclosure build() => _build();

  _$Disclosure _build() {
    final _$result = _$v ??
        _$Disclosure._(
          assertionId: BuiltValueNullFieldError.checkNotNull(
              assertionId, r'Disclosure', 'assertionId'),
          character: BuiltValueNullFieldError.checkNotNull(
              character, r'Disclosure', 'character'),
          learnedHere: learnedHere,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
