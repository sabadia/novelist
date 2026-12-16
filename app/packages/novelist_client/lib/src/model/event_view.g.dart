// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EventView extends EventView {
  @override
  final BuiltMap<String, JsonObject?> data;
  @override
  final int id;
  @override
  final String type;

  factory _$EventView([void Function(EventViewBuilder)? updates]) =>
      (EventViewBuilder()..update(updates))._build();

  _$EventView._({required this.data, required this.id, required this.type})
      : super._();
  @override
  EventView rebuild(void Function(EventViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EventViewBuilder toBuilder() => EventViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EventView &&
        data == other.data &&
        id == other.id &&
        type == other.type;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, data.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EventView')
          ..add('data', data)
          ..add('id', id)
          ..add('type', type))
        .toString();
  }
}

class EventViewBuilder implements Builder<EventView, EventViewBuilder> {
  _$EventView? _$v;

  MapBuilder<String, JsonObject?>? _data;
  MapBuilder<String, JsonObject?> get data =>
      _$this._data ??= MapBuilder<String, JsonObject?>();
  set data(MapBuilder<String, JsonObject?>? data) => _$this._data = data;

  int? _id;
  int? get id => _$this._id;
  set id(int? id) => _$this._id = id;

  String? _type;
  String? get type => _$this._type;
  set type(String? type) => _$this._type = type;

  EventViewBuilder() {
    EventView._defaults(this);
  }

  EventViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _data = $v.data.toBuilder();
      _id = $v.id;
      _type = $v.type;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EventView other) {
    _$v = other as _$EventView;
  }

  @override
  void update(void Function(EventViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EventView build() => _build();

  _$EventView _build() {
    _$EventView _$result;
    try {
      _$result = _$v ??
          _$EventView._(
            data: data.build(),
            id: BuiltValueNullFieldError.checkNotNull(id, r'EventView', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'EventView', 'type'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'EventView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
