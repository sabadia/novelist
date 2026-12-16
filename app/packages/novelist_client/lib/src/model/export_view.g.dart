// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ExportView extends ExportView {
  @override
  final String branchId;
  @override
  final DateTime? createdAt;
  @override
  final bool expired;
  @override
  final DateTime? expiresAt;
  @override
  final String filename;
  @override
  final ExportFormat format;
  @override
  final String id;
  @override
  final String novelId;
  @override
  final int sizeBytes;
  @override
  final int words;

  factory _$ExportView([void Function(ExportViewBuilder)? updates]) =>
      (ExportViewBuilder()..update(updates))._build();

  _$ExportView._(
      {required this.branchId,
      this.createdAt,
      required this.expired,
      this.expiresAt,
      required this.filename,
      required this.format,
      required this.id,
      required this.novelId,
      required this.sizeBytes,
      required this.words})
      : super._();
  @override
  ExportView rebuild(void Function(ExportViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ExportViewBuilder toBuilder() => ExportViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ExportView &&
        branchId == other.branchId &&
        createdAt == other.createdAt &&
        expired == other.expired &&
        expiresAt == other.expiresAt &&
        filename == other.filename &&
        format == other.format &&
        id == other.id &&
        novelId == other.novelId &&
        sizeBytes == other.sizeBytes &&
        words == other.words;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, branchId.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, expired.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jc(_$hash, filename.hashCode);
    _$hash = $jc(_$hash, format.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, novelId.hashCode);
    _$hash = $jc(_$hash, sizeBytes.hashCode);
    _$hash = $jc(_$hash, words.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ExportView')
          ..add('branchId', branchId)
          ..add('createdAt', createdAt)
          ..add('expired', expired)
          ..add('expiresAt', expiresAt)
          ..add('filename', filename)
          ..add('format', format)
          ..add('id', id)
          ..add('novelId', novelId)
          ..add('sizeBytes', sizeBytes)
          ..add('words', words))
        .toString();
  }
}

class ExportViewBuilder implements Builder<ExportView, ExportViewBuilder> {
  _$ExportView? _$v;

  String? _branchId;
  String? get branchId => _$this._branchId;
  set branchId(String? branchId) => _$this._branchId = branchId;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  bool? _expired;
  bool? get expired => _$this._expired;
  set expired(bool? expired) => _$this._expired = expired;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  String? _filename;
  String? get filename => _$this._filename;
  set filename(String? filename) => _$this._filename = filename;

  ExportFormat? _format;
  ExportFormat? get format => _$this._format;
  set format(ExportFormat? format) => _$this._format = format;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _novelId;
  String? get novelId => _$this._novelId;
  set novelId(String? novelId) => _$this._novelId = novelId;

  int? _sizeBytes;
  int? get sizeBytes => _$this._sizeBytes;
  set sizeBytes(int? sizeBytes) => _$this._sizeBytes = sizeBytes;

  int? _words;
  int? get words => _$this._words;
  set words(int? words) => _$this._words = words;

  ExportViewBuilder() {
    ExportView._defaults(this);
  }

  ExportViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _branchId = $v.branchId;
      _createdAt = $v.createdAt;
      _expired = $v.expired;
      _expiresAt = $v.expiresAt;
      _filename = $v.filename;
      _format = $v.format;
      _id = $v.id;
      _novelId = $v.novelId;
      _sizeBytes = $v.sizeBytes;
      _words = $v.words;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ExportView other) {
    _$v = other as _$ExportView;
  }

  @override
  void update(void Function(ExportViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ExportView build() => _build();

  _$ExportView _build() {
    final _$result = _$v ??
        _$ExportView._(
          branchId: BuiltValueNullFieldError.checkNotNull(
              branchId, r'ExportView', 'branchId'),
          createdAt: createdAt,
          expired: BuiltValueNullFieldError.checkNotNull(
              expired, r'ExportView', 'expired'),
          expiresAt: expiresAt,
          filename: BuiltValueNullFieldError.checkNotNull(
              filename, r'ExportView', 'filename'),
          format: BuiltValueNullFieldError.checkNotNull(
              format, r'ExportView', 'format'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'ExportView', 'id'),
          novelId: BuiltValueNullFieldError.checkNotNull(
              novelId, r'ExportView', 'novelId'),
          sizeBytes: BuiltValueNullFieldError.checkNotNull(
              sizeBytes, r'ExportView', 'sizeBytes'),
          words: BuiltValueNullFieldError.checkNotNull(
              words, r'ExportView', 'words'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
