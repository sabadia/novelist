// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'use.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Use extends Use {
  @override
  final String character;
  @override
  final String uses;

  factory _$Use([void Function(UseBuilder)? updates]) =>
      (UseBuilder()..update(updates))._build();

  _$Use._({required this.character, required this.uses}) : super._();
  @override
  Use rebuild(void Function(UseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UseBuilder toBuilder() => UseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Use && character == other.character && uses == other.uses;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, character.hashCode);
    _$hash = $jc(_$hash, uses.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Use')
          ..add('character', character)
          ..add('uses', uses))
        .toString();
  }
}

class UseBuilder implements Builder<Use, UseBuilder> {
  _$Use? _$v;

  String? _character;
  String? get character => _$this._character;
  set character(String? character) => _$this._character = character;

  String? _uses;
  String? get uses => _$this._uses;
  set uses(String? uses) => _$this._uses = uses;

  UseBuilder() {
    Use._defaults(this);
  }

  UseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _character = $v.character;
      _uses = $v.uses;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Use other) {
    _$v = other as _$Use;
  }

  @override
  void update(void Function(UseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Use build() => _build();

  _$Use _build() {
    final _$result = _$v ??
        _$Use._(
          character: BuiltValueNullFieldError.checkNotNull(
              character, r'Use', 'character'),
          uses: BuiltValueNullFieldError.checkNotNull(uses, r'Use', 'uses'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
