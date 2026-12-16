// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resolve.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Resolve extends Resolve {
  @override
  final int at;

  factory _$Resolve([void Function(ResolveBuilder)? updates]) =>
      (ResolveBuilder()..update(updates))._build();

  _$Resolve._({required this.at}) : super._();
  @override
  Resolve rebuild(void Function(ResolveBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ResolveBuilder toBuilder() => ResolveBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Resolve && at == other.at;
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
    return (newBuiltValueToStringHelper(r'Resolve')..add('at', at)).toString();
  }
}

class ResolveBuilder implements Builder<Resolve, ResolveBuilder> {
  _$Resolve? _$v;

  int? _at;
  int? get at => _$this._at;
  set at(int? at) => _$this._at = at;

  ResolveBuilder() {
    Resolve._defaults(this);
  }

  ResolveBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _at = $v.at;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Resolve other) {
    _$v = other as _$Resolve;
  }

  @override
  void update(void Function(ResolveBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Resolve build() => _build();

  _$Resolve _build() {
    final _$result = _$v ??
        _$Resolve._(
          at: BuiltValueNullFieldError.checkNotNull(at, r'Resolve', 'at'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
