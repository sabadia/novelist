// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manifest.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Manifest extends Manifest {
  @override
  final int budgetTokens;
  @override
  final String digest;
  @override
  final BuiltList<ManifestEntry> entries;
  @override
  final String prefixDigest;
  @override
  final int prefixTokens;
  @override
  final int usedTokens;

  factory _$Manifest([void Function(ManifestBuilder)? updates]) =>
      (ManifestBuilder()..update(updates))._build();

  _$Manifest._(
      {required this.budgetTokens,
      required this.digest,
      required this.entries,
      required this.prefixDigest,
      required this.prefixTokens,
      required this.usedTokens})
      : super._();
  @override
  Manifest rebuild(void Function(ManifestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ManifestBuilder toBuilder() => ManifestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Manifest &&
        budgetTokens == other.budgetTokens &&
        digest == other.digest &&
        entries == other.entries &&
        prefixDigest == other.prefixDigest &&
        prefixTokens == other.prefixTokens &&
        usedTokens == other.usedTokens;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, budgetTokens.hashCode);
    _$hash = $jc(_$hash, digest.hashCode);
    _$hash = $jc(_$hash, entries.hashCode);
    _$hash = $jc(_$hash, prefixDigest.hashCode);
    _$hash = $jc(_$hash, prefixTokens.hashCode);
    _$hash = $jc(_$hash, usedTokens.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Manifest')
          ..add('budgetTokens', budgetTokens)
          ..add('digest', digest)
          ..add('entries', entries)
          ..add('prefixDigest', prefixDigest)
          ..add('prefixTokens', prefixTokens)
          ..add('usedTokens', usedTokens))
        .toString();
  }
}

class ManifestBuilder implements Builder<Manifest, ManifestBuilder> {
  _$Manifest? _$v;

  int? _budgetTokens;
  int? get budgetTokens => _$this._budgetTokens;
  set budgetTokens(int? budgetTokens) => _$this._budgetTokens = budgetTokens;

  String? _digest;
  String? get digest => _$this._digest;
  set digest(String? digest) => _$this._digest = digest;

  ListBuilder<ManifestEntry>? _entries;
  ListBuilder<ManifestEntry> get entries =>
      _$this._entries ??= ListBuilder<ManifestEntry>();
  set entries(ListBuilder<ManifestEntry>? entries) => _$this._entries = entries;

  String? _prefixDigest;
  String? get prefixDigest => _$this._prefixDigest;
  set prefixDigest(String? prefixDigest) => _$this._prefixDigest = prefixDigest;

  int? _prefixTokens;
  int? get prefixTokens => _$this._prefixTokens;
  set prefixTokens(int? prefixTokens) => _$this._prefixTokens = prefixTokens;

  int? _usedTokens;
  int? get usedTokens => _$this._usedTokens;
  set usedTokens(int? usedTokens) => _$this._usedTokens = usedTokens;

  ManifestBuilder() {
    Manifest._defaults(this);
  }

  ManifestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _budgetTokens = $v.budgetTokens;
      _digest = $v.digest;
      _entries = $v.entries.toBuilder();
      _prefixDigest = $v.prefixDigest;
      _prefixTokens = $v.prefixTokens;
      _usedTokens = $v.usedTokens;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Manifest other) {
    _$v = other as _$Manifest;
  }

  @override
  void update(void Function(ManifestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Manifest build() => _build();

  _$Manifest _build() {
    _$Manifest _$result;
    try {
      _$result = _$v ??
          _$Manifest._(
            budgetTokens: BuiltValueNullFieldError.checkNotNull(
                budgetTokens, r'Manifest', 'budgetTokens'),
            digest: BuiltValueNullFieldError.checkNotNull(
                digest, r'Manifest', 'digest'),
            entries: entries.build(),
            prefixDigest: BuiltValueNullFieldError.checkNotNull(
                prefixDigest, r'Manifest', 'prefixDigest'),
            prefixTokens: BuiltValueNullFieldError.checkNotNull(
                prefixTokens, r'Manifest', 'prefixTokens'),
            usedTokens: BuiltValueNullFieldError.checkNotNull(
                usedTokens, r'Manifest', 'usedTokens'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'entries';
        entries.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Manifest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
