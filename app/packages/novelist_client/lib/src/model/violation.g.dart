// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'violation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Violation extends Violation {
  @override
  final BuiltList<String>? assertionIds;
  @override
  final String? character;
  @override
  final ViolationCode code;
  @override
  final String message;

  factory _$Violation([void Function(ViolationBuilder)? updates]) =>
      (ViolationBuilder()..update(updates))._build();

  _$Violation._(
      {this.assertionIds,
      this.character,
      required this.code,
      required this.message})
      : super._();
  @override
  Violation rebuild(void Function(ViolationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ViolationBuilder toBuilder() => ViolationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Violation &&
        assertionIds == other.assertionIds &&
        character == other.character &&
        code == other.code &&
        message == other.message;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assertionIds.hashCode);
    _$hash = $jc(_$hash, character.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Violation')
          ..add('assertionIds', assertionIds)
          ..add('character', character)
          ..add('code', code)
          ..add('message', message))
        .toString();
  }
}

class ViolationBuilder implements Builder<Violation, ViolationBuilder> {
  _$Violation? _$v;

  ListBuilder<String>? _assertionIds;
  ListBuilder<String> get assertionIds =>
      _$this._assertionIds ??= ListBuilder<String>();
  set assertionIds(ListBuilder<String>? assertionIds) =>
      _$this._assertionIds = assertionIds;

  String? _character;
  String? get character => _$this._character;
  set character(String? character) => _$this._character = character;

  ViolationCode? _code;
  ViolationCode? get code => _$this._code;
  set code(ViolationCode? code) => _$this._code = code;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  ViolationBuilder() {
    Violation._defaults(this);
  }

  ViolationBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assertionIds = $v.assertionIds?.toBuilder();
      _character = $v.character;
      _code = $v.code;
      _message = $v.message;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Violation other) {
    _$v = other as _$Violation;
  }

  @override
  void update(void Function(ViolationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Violation build() => _build();

  _$Violation _build() {
    _$Violation _$result;
    try {
      _$result = _$v ??
          _$Violation._(
            assertionIds: _assertionIds?.build(),
            character: character,
            code: BuiltValueNullFieldError.checkNotNull(
                code, r'Violation', 'code'),
            message: BuiltValueNullFieldError.checkNotNull(
                message, r'Violation', 'message'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'assertionIds';
        _assertionIds?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Violation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
