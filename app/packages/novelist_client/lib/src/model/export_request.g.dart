// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ExportRequest extends ExportRequest {
  @override
  final ExportFormat format;

  factory _$ExportRequest([void Function(ExportRequestBuilder)? updates]) =>
      (ExportRequestBuilder()..update(updates))._build();

  _$ExportRequest._({required this.format}) : super._();
  @override
  ExportRequest rebuild(void Function(ExportRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ExportRequestBuilder toBuilder() => ExportRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ExportRequest && format == other.format;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, format.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ExportRequest')
          ..add('format', format))
        .toString();
  }
}

class ExportRequestBuilder
    implements Builder<ExportRequest, ExportRequestBuilder> {
  _$ExportRequest? _$v;

  ExportFormat? _format;
  ExportFormat? get format => _$this._format;
  set format(ExportFormat? format) => _$this._format = format;

  ExportRequestBuilder() {
    ExportRequest._defaults(this);
  }

  ExportRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _format = $v.format;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ExportRequest other) {
    _$v = other as _$ExportRequest;
  }

  @override
  void update(void Function(ExportRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ExportRequest build() => _build();

  _$ExportRequest _build() {
    final _$result = _$v ??
        _$ExportRequest._(
          format: BuiltValueNullFieldError.checkNotNull(
              format, r'ExportRequest', 'format'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
