// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'embedding_entry.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EmbeddingEntry extends EmbeddingEntry {
  @override
  final int? dimension;
  @override
  final String model;
  @override
  final String providerId;
  @override
  final bool? uncensored;

  factory _$EmbeddingEntry([void Function(EmbeddingEntryBuilder)? updates]) =>
      (EmbeddingEntryBuilder()..update(updates))._build();

  _$EmbeddingEntry._(
      {this.dimension,
      required this.model,
      required this.providerId,
      this.uncensored})
      : super._();
  @override
  EmbeddingEntry rebuild(void Function(EmbeddingEntryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EmbeddingEntryBuilder toBuilder() => EmbeddingEntryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EmbeddingEntry &&
        dimension == other.dimension &&
        model == other.model &&
        providerId == other.providerId &&
        uncensored == other.uncensored;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, dimension.hashCode);
    _$hash = $jc(_$hash, model.hashCode);
    _$hash = $jc(_$hash, providerId.hashCode);
    _$hash = $jc(_$hash, uncensored.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EmbeddingEntry')
          ..add('dimension', dimension)
          ..add('model', model)
          ..add('providerId', providerId)
          ..add('uncensored', uncensored))
        .toString();
  }
}

class EmbeddingEntryBuilder
    implements Builder<EmbeddingEntry, EmbeddingEntryBuilder> {
  _$EmbeddingEntry? _$v;

  int? _dimension;
  int? get dimension => _$this._dimension;
  set dimension(int? dimension) => _$this._dimension = dimension;

  String? _model;
  String? get model => _$this._model;
  set model(String? model) => _$this._model = model;

  String? _providerId;
  String? get providerId => _$this._providerId;
  set providerId(String? providerId) => _$this._providerId = providerId;

  bool? _uncensored;
  bool? get uncensored => _$this._uncensored;
  set uncensored(bool? uncensored) => _$this._uncensored = uncensored;

  EmbeddingEntryBuilder() {
    EmbeddingEntry._defaults(this);
  }

  EmbeddingEntryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _dimension = $v.dimension;
      _model = $v.model;
      _providerId = $v.providerId;
      _uncensored = $v.uncensored;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EmbeddingEntry other) {
    _$v = other as _$EmbeddingEntry;
  }

  @override
  void update(void Function(EmbeddingEntryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EmbeddingEntry build() => _build();

  _$EmbeddingEntry _build() {
    final _$result = _$v ??
        _$EmbeddingEntry._(
          dimension: dimension,
          model: BuiltValueNullFieldError.checkNotNull(
              model, r'EmbeddingEntry', 'model'),
          providerId: BuiltValueNullFieldError.checkNotNull(
              providerId, r'EmbeddingEntry', 'providerId'),
          uncensored: uncensored,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
