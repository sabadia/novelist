// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_page.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EventPage extends EventPage {
  @override
  final int cursor;
  @override
  final BuiltList<EventView> items;
  @override
  final JobStatus status;

  factory _$EventPage([void Function(EventPageBuilder)? updates]) =>
      (EventPageBuilder()..update(updates))._build();

  _$EventPage._(
      {required this.cursor, required this.items, required this.status})
      : super._();
  @override
  EventPage rebuild(void Function(EventPageBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EventPageBuilder toBuilder() => EventPageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EventPage &&
        cursor == other.cursor &&
        items == other.items &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, cursor.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EventPage')
          ..add('cursor', cursor)
          ..add('items', items)
          ..add('status', status))
        .toString();
  }
}

class EventPageBuilder implements Builder<EventPage, EventPageBuilder> {
  _$EventPage? _$v;

  int? _cursor;
  int? get cursor => _$this._cursor;
  set cursor(int? cursor) => _$this._cursor = cursor;

  ListBuilder<EventView>? _items;
  ListBuilder<EventView> get items =>
      _$this._items ??= ListBuilder<EventView>();
  set items(ListBuilder<EventView>? items) => _$this._items = items;

  JobStatus? _status;
  JobStatus? get status => _$this._status;
  set status(JobStatus? status) => _$this._status = status;

  EventPageBuilder() {
    EventPage._defaults(this);
  }

  EventPageBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _cursor = $v.cursor;
      _items = $v.items.toBuilder();
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EventPage other) {
    _$v = other as _$EventPage;
  }

  @override
  void update(void Function(EventPageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EventPage build() => _build();

  _$EventPage _build() {
    _$EventPage _$result;
    try {
      _$result = _$v ??
          _$EventPage._(
            cursor: BuiltValueNullFieldError.checkNotNull(
                cursor, r'EventPage', 'cursor'),
            items: items.build(),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'EventPage', 'status'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'EventPage', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
