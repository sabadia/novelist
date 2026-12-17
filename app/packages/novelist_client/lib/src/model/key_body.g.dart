// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'key_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$KeyBody extends KeyBody {
  @override
  final String apiKey;

  factory _$KeyBody([void Function(KeyBodyBuilder)? updates]) =>
      (KeyBodyBuilder()..update(updates))._build();

  _$KeyBody._({required this.apiKey}) : super._();
  @override
  KeyBody rebuild(void Function(KeyBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  KeyBodyBuilder toBuilder() => KeyBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is KeyBody && apiKey == other.apiKey;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, apiKey.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'KeyBody')..add('apiKey', apiKey))
        .toString();
  }
}

class KeyBodyBuilder implements Builder<KeyBody, KeyBodyBuilder> {
  _$KeyBody? _$v;

  String? _apiKey;
  String? get apiKey => _$this._apiKey;
  set apiKey(String? apiKey) => _$this._apiKey = apiKey;

  KeyBodyBuilder() {
    KeyBody._defaults(this);
  }

  KeyBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _apiKey = $v.apiKey;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(KeyBody other) {
    _$v = other as _$KeyBody;
  }

  @override
  void update(void Function(KeyBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  KeyBody build() => _build();

  _$KeyBody _build() {
    final _$result = _$v ??
        _$KeyBody._(
          apiKey: BuiltValueNullFieldError.checkNotNull(
              apiKey, r'KeyBody', 'apiKey'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
