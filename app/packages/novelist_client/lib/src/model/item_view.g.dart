// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ItemViewStateEnum _$itemViewStateEnum_open =
    const ItemViewStateEnum._('open');
const ItemViewStateEnum _$itemViewStateEnum_resolved =
    const ItemViewStateEnum._('resolved');

ItemViewStateEnum _$itemViewStateEnumValueOf(String name) {
  switch (name) {
    case 'open':
      return _$itemViewStateEnum_open;
    case 'resolved':
      return _$itemViewStateEnum_resolved;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ItemViewStateEnum> _$itemViewStateEnumValues =
    BuiltSet<ItemViewStateEnum>(const <ItemViewStateEnum>[
  _$itemViewStateEnum_open,
  _$itemViewStateEnum_resolved,
]);

Serializer<ItemViewStateEnum> _$itemViewStateEnumSerializer =
    _$ItemViewStateEnumSerializer();

class _$ItemViewStateEnumSerializer
    implements PrimitiveSerializer<ItemViewStateEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'open': 'open',
    'resolved': 'resolved',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'open': 'open',
    'resolved': 'resolved',
  };

  @override
  final Iterable<Type> types = const <Type>[ItemViewStateEnum];
  @override
  final String wireName = 'ItemViewStateEnum';

  @override
  Object serialize(Serializers serializers, ItemViewStateEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ItemViewStateEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ItemViewStateEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ItemView extends ItemView {
  @override
  final String id;
  @override
  final int opensAt;
  @override
  final int position;
  @override
  final int? resolvedAt;
  @override
  final ItemViewStateEnum state;
  @override
  final String text;

  factory _$ItemView([void Function(ItemViewBuilder)? updates]) =>
      (ItemViewBuilder()..update(updates))._build();

  _$ItemView._(
      {required this.id,
      required this.opensAt,
      required this.position,
      this.resolvedAt,
      required this.state,
      required this.text})
      : super._();
  @override
  ItemView rebuild(void Function(ItemViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemViewBuilder toBuilder() => ItemViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemView &&
        id == other.id &&
        opensAt == other.opensAt &&
        position == other.position &&
        resolvedAt == other.resolvedAt &&
        state == other.state &&
        text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, opensAt.hashCode);
    _$hash = $jc(_$hash, position.hashCode);
    _$hash = $jc(_$hash, resolvedAt.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ItemView')
          ..add('id', id)
          ..add('opensAt', opensAt)
          ..add('position', position)
          ..add('resolvedAt', resolvedAt)
          ..add('state', state)
          ..add('text', text))
        .toString();
  }
}

class ItemViewBuilder implements Builder<ItemView, ItemViewBuilder> {
  _$ItemView? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  int? _opensAt;
  int? get opensAt => _$this._opensAt;
  set opensAt(int? opensAt) => _$this._opensAt = opensAt;

  int? _position;
  int? get position => _$this._position;
  set position(int? position) => _$this._position = position;

  int? _resolvedAt;
  int? get resolvedAt => _$this._resolvedAt;
  set resolvedAt(int? resolvedAt) => _$this._resolvedAt = resolvedAt;

  ItemViewStateEnum? _state;
  ItemViewStateEnum? get state => _$this._state;
  set state(ItemViewStateEnum? state) => _$this._state = state;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  ItemViewBuilder() {
    ItemView._defaults(this);
  }

  ItemViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _opensAt = $v.opensAt;
      _position = $v.position;
      _resolvedAt = $v.resolvedAt;
      _state = $v.state;
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ItemView other) {
    _$v = other as _$ItemView;
  }

  @override
  void update(void Function(ItemViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemView build() => _build();

  _$ItemView _build() {
    final _$result = _$v ??
        _$ItemView._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'ItemView', 'id'),
          opensAt: BuiltValueNullFieldError.checkNotNull(
              opensAt, r'ItemView', 'opensAt'),
          position: BuiltValueNullFieldError.checkNotNull(
              position, r'ItemView', 'position'),
          resolvedAt: resolvedAt,
          state: BuiltValueNullFieldError.checkNotNull(
              state, r'ItemView', 'state'),
          text:
              BuiltValueNullFieldError.checkNotNull(text, r'ItemView', 'text'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
