// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ImportBody extends ImportBody {
  @override
  final bool? overwrite;

  factory _$ImportBody([void Function(ImportBodyBuilder)? updates]) =>
      (ImportBodyBuilder()..update(updates))._build();

  _$ImportBody._({this.overwrite}) : super._();
  @override
  ImportBody rebuild(void Function(ImportBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImportBodyBuilder toBuilder() => ImportBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImportBody && overwrite == other.overwrite;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, overwrite.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImportBody')
          ..add('overwrite', overwrite))
        .toString();
  }
}

class ImportBodyBuilder implements Builder<ImportBody, ImportBodyBuilder> {
  _$ImportBody? _$v;

  bool? _overwrite;
  bool? get overwrite => _$this._overwrite;
  set overwrite(bool? overwrite) => _$this._overwrite = overwrite;

  ImportBodyBuilder() {
    ImportBody._defaults(this);
  }

  ImportBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _overwrite = $v.overwrite;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImportBody other) {
    _$v = other as _$ImportBody;
  }

  @override
  void update(void Function(ImportBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImportBody build() => _build();

  _$ImportBody _build() {
    final _$result = _$v ??
        _$ImportBody._(
          overwrite: overwrite,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
