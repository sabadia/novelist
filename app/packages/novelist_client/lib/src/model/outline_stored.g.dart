// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outline_stored.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OutlineStored extends OutlineStored {
  @override
  final int scenes;

  factory _$OutlineStored([void Function(OutlineStoredBuilder)? updates]) =>
      (OutlineStoredBuilder()..update(updates))._build();

  _$OutlineStored._({required this.scenes}) : super._();
  @override
  OutlineStored rebuild(void Function(OutlineStoredBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OutlineStoredBuilder toBuilder() => OutlineStoredBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OutlineStored && scenes == other.scenes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, scenes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OutlineStored')
          ..add('scenes', scenes))
        .toString();
  }
}

class OutlineStoredBuilder
    implements Builder<OutlineStored, OutlineStoredBuilder> {
  _$OutlineStored? _$v;

  int? _scenes;
  int? get scenes => _$this._scenes;
  set scenes(int? scenes) => _$this._scenes = scenes;

  OutlineStoredBuilder() {
    OutlineStored._defaults(this);
  }

  OutlineStoredBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _scenes = $v.scenes;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OutlineStored other) {
    _$v = other as _$OutlineStored;
  }

  @override
  void update(void Function(OutlineStoredBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OutlineStored build() => _build();

  _$OutlineStored _build() {
    final _$result = _$v ??
        _$OutlineStored._(
          scenes: BuiltValueNullFieldError.checkNotNull(
              scenes, r'OutlineStored', 'scenes'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
