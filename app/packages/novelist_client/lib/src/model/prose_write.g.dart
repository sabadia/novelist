// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prose_write.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProseWrite extends ProseWrite {
  @override
  final String text;

  factory _$ProseWrite([void Function(ProseWriteBuilder)? updates]) =>
      (ProseWriteBuilder()..update(updates))._build();

  _$ProseWrite._({required this.text}) : super._();
  @override
  ProseWrite rebuild(void Function(ProseWriteBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProseWriteBuilder toBuilder() => ProseWriteBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProseWrite && text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProseWrite')..add('text', text))
        .toString();
  }
}

class ProseWriteBuilder implements Builder<ProseWrite, ProseWriteBuilder> {
  _$ProseWrite? _$v;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  ProseWriteBuilder() {
    ProseWrite._defaults(this);
  }

  ProseWriteBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProseWrite other) {
    _$v = other as _$ProseWrite;
  }

  @override
  void update(void Function(ProseWriteBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProseWrite build() => _build();

  _$ProseWrite _build() {
    final _$result = _$v ??
        _$ProseWrite._(
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'ProseWrite', 'text'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
