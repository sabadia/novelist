// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manifest_entry.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ManifestEntryOutcomeEnum _$manifestEntryOutcomeEnum_included =
    const ManifestEntryOutcomeEnum._('included');
const ManifestEntryOutcomeEnum _$manifestEntryOutcomeEnum_trimmed =
    const ManifestEntryOutcomeEnum._('trimmed');
const ManifestEntryOutcomeEnum _$manifestEntryOutcomeEnum_omitted =
    const ManifestEntryOutcomeEnum._('omitted');

ManifestEntryOutcomeEnum _$manifestEntryOutcomeEnumValueOf(String name) {
  switch (name) {
    case 'included':
      return _$manifestEntryOutcomeEnum_included;
    case 'trimmed':
      return _$manifestEntryOutcomeEnum_trimmed;
    case 'omitted':
      return _$manifestEntryOutcomeEnum_omitted;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ManifestEntryOutcomeEnum> _$manifestEntryOutcomeEnumValues =
    BuiltSet<ManifestEntryOutcomeEnum>(const <ManifestEntryOutcomeEnum>[
  _$manifestEntryOutcomeEnum_included,
  _$manifestEntryOutcomeEnum_trimmed,
  _$manifestEntryOutcomeEnum_omitted,
]);

Serializer<ManifestEntryOutcomeEnum> _$manifestEntryOutcomeEnumSerializer =
    _$ManifestEntryOutcomeEnumSerializer();

class _$ManifestEntryOutcomeEnumSerializer
    implements PrimitiveSerializer<ManifestEntryOutcomeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'included': 'included',
    'trimmed': 'trimmed',
    'omitted': 'omitted',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'included': 'included',
    'trimmed': 'trimmed',
    'omitted': 'omitted',
  };

  @override
  final Iterable<Type> types = const <Type>[ManifestEntryOutcomeEnum];
  @override
  final String wireName = 'ManifestEntryOutcomeEnum';

  @override
  Object serialize(Serializers serializers, ManifestEntryOutcomeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ManifestEntryOutcomeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ManifestEntryOutcomeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ManifestEntry extends ManifestEntry {
  @override
  final int itemsAvailable;
  @override
  final int itemsIncluded;
  @override
  final ManifestEntryOutcomeEnum outcome;
  @override
  final String packet;
  @override
  final BuiltList<String>? sourceIds;
  @override
  final int tokens;

  factory _$ManifestEntry([void Function(ManifestEntryBuilder)? updates]) =>
      (ManifestEntryBuilder()..update(updates))._build();

  _$ManifestEntry._(
      {required this.itemsAvailable,
      required this.itemsIncluded,
      required this.outcome,
      required this.packet,
      this.sourceIds,
      required this.tokens})
      : super._();
  @override
  ManifestEntry rebuild(void Function(ManifestEntryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ManifestEntryBuilder toBuilder() => ManifestEntryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ManifestEntry &&
        itemsAvailable == other.itemsAvailable &&
        itemsIncluded == other.itemsIncluded &&
        outcome == other.outcome &&
        packet == other.packet &&
        sourceIds == other.sourceIds &&
        tokens == other.tokens;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, itemsAvailable.hashCode);
    _$hash = $jc(_$hash, itemsIncluded.hashCode);
    _$hash = $jc(_$hash, outcome.hashCode);
    _$hash = $jc(_$hash, packet.hashCode);
    _$hash = $jc(_$hash, sourceIds.hashCode);
    _$hash = $jc(_$hash, tokens.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ManifestEntry')
          ..add('itemsAvailable', itemsAvailable)
          ..add('itemsIncluded', itemsIncluded)
          ..add('outcome', outcome)
          ..add('packet', packet)
          ..add('sourceIds', sourceIds)
          ..add('tokens', tokens))
        .toString();
  }
}

class ManifestEntryBuilder
    implements Builder<ManifestEntry, ManifestEntryBuilder> {
  _$ManifestEntry? _$v;

  int? _itemsAvailable;
  int? get itemsAvailable => _$this._itemsAvailable;
  set itemsAvailable(int? itemsAvailable) =>
      _$this._itemsAvailable = itemsAvailable;

  int? _itemsIncluded;
  int? get itemsIncluded => _$this._itemsIncluded;
  set itemsIncluded(int? itemsIncluded) =>
      _$this._itemsIncluded = itemsIncluded;

  ManifestEntryOutcomeEnum? _outcome;
  ManifestEntryOutcomeEnum? get outcome => _$this._outcome;
  set outcome(ManifestEntryOutcomeEnum? outcome) => _$this._outcome = outcome;

  String? _packet;
  String? get packet => _$this._packet;
  set packet(String? packet) => _$this._packet = packet;

  ListBuilder<String>? _sourceIds;
  ListBuilder<String> get sourceIds =>
      _$this._sourceIds ??= ListBuilder<String>();
  set sourceIds(ListBuilder<String>? sourceIds) =>
      _$this._sourceIds = sourceIds;

  int? _tokens;
  int? get tokens => _$this._tokens;
  set tokens(int? tokens) => _$this._tokens = tokens;

  ManifestEntryBuilder() {
    ManifestEntry._defaults(this);
  }

  ManifestEntryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _itemsAvailable = $v.itemsAvailable;
      _itemsIncluded = $v.itemsIncluded;
      _outcome = $v.outcome;
      _packet = $v.packet;
      _sourceIds = $v.sourceIds?.toBuilder();
      _tokens = $v.tokens;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ManifestEntry other) {
    _$v = other as _$ManifestEntry;
  }

  @override
  void update(void Function(ManifestEntryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ManifestEntry build() => _build();

  _$ManifestEntry _build() {
    _$ManifestEntry _$result;
    try {
      _$result = _$v ??
          _$ManifestEntry._(
            itemsAvailable: BuiltValueNullFieldError.checkNotNull(
                itemsAvailable, r'ManifestEntry', 'itemsAvailable'),
            itemsIncluded: BuiltValueNullFieldError.checkNotNull(
                itemsIncluded, r'ManifestEntry', 'itemsIncluded'),
            outcome: BuiltValueNullFieldError.checkNotNull(
                outcome, r'ManifestEntry', 'outcome'),
            packet: BuiltValueNullFieldError.checkNotNull(
                packet, r'ManifestEntry', 'packet'),
            sourceIds: _sourceIds?.build(),
            tokens: BuiltValueNullFieldError.checkNotNull(
                tokens, r'ManifestEntry', 'tokens'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'sourceIds';
        _sourceIds?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ManifestEntry', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
