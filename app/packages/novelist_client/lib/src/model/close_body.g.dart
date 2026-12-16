// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'close_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CloseBody extends CloseBody {
  @override
  final int at;

  factory _$CloseBody([void Function(CloseBodyBuilder)? updates]) =>
      (CloseBodyBuilder()..update(updates))._build();

  _$CloseBody._({required this.at}) : super._();
  @override
  CloseBody rebuild(void Function(CloseBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CloseBodyBuilder toBuilder() => CloseBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CloseBody && at == other.at;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, at.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CloseBody')..add('at', at))
        .toString();
  }
}

class CloseBodyBuilder implements Builder<CloseBody, CloseBodyBuilder> {
  _$CloseBody? _$v;

  int? _at;
  int? get at => _$this._at;
  set at(int? at) => _$this._at = at;

  CloseBodyBuilder() {
    CloseBody._defaults(this);
  }

  CloseBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _at = $v.at;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CloseBody other) {
    _$v = other as _$CloseBody;
  }

  @override
  void update(void Function(CloseBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CloseBody build() => _build();

  _$CloseBody _build() {
    final _$result = _$v ??
        _$CloseBody._(
          at: BuiltValueNullFieldError.checkNotNull(at, r'CloseBody', 'at'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
