// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ChangeViewOpEnum _$changeViewOpEnum_equal =
    const ChangeViewOpEnum._('equal');
const ChangeViewOpEnum _$changeViewOpEnum_insert =
    const ChangeViewOpEnum._('insert');
const ChangeViewOpEnum _$changeViewOpEnum_delete =
    const ChangeViewOpEnum._('delete');
const ChangeViewOpEnum _$changeViewOpEnum_replace =
    const ChangeViewOpEnum._('replace');

ChangeViewOpEnum _$changeViewOpEnumValueOf(String name) {
  switch (name) {
    case 'equal':
      return _$changeViewOpEnum_equal;
    case 'insert':
      return _$changeViewOpEnum_insert;
    case 'delete':
      return _$changeViewOpEnum_delete;
    case 'replace':
      return _$changeViewOpEnum_replace;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ChangeViewOpEnum> _$changeViewOpEnumValues =
    BuiltSet<ChangeViewOpEnum>(const <ChangeViewOpEnum>[
  _$changeViewOpEnum_equal,
  _$changeViewOpEnum_insert,
  _$changeViewOpEnum_delete,
  _$changeViewOpEnum_replace,
]);

Serializer<ChangeViewOpEnum> _$changeViewOpEnumSerializer =
    _$ChangeViewOpEnumSerializer();

class _$ChangeViewOpEnumSerializer
    implements PrimitiveSerializer<ChangeViewOpEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'equal': 'equal',
    'insert': 'insert',
    'delete': 'delete',
    'replace': 'replace',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'equal': 'equal',
    'insert': 'insert',
    'delete': 'delete',
    'replace': 'replace',
  };

  @override
  final Iterable<Type> types = const <Type>[ChangeViewOpEnum];
  @override
  final String wireName = 'ChangeViewOpEnum';

  @override
  Object serialize(Serializers serializers, ChangeViewOpEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ChangeViewOpEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ChangeViewOpEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ChangeView extends ChangeView {
  @override
  final BuiltList<String> after;
  @override
  final BuiltList<String> before;
  @override
  final ChangeViewOpEnum op;

  factory _$ChangeView([void Function(ChangeViewBuilder)? updates]) =>
      (ChangeViewBuilder()..update(updates))._build();

  _$ChangeView._({required this.after, required this.before, required this.op})
      : super._();
  @override
  ChangeView rebuild(void Function(ChangeViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ChangeViewBuilder toBuilder() => ChangeViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ChangeView &&
        after == other.after &&
        before == other.before &&
        op == other.op;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, after.hashCode);
    _$hash = $jc(_$hash, before.hashCode);
    _$hash = $jc(_$hash, op.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ChangeView')
          ..add('after', after)
          ..add('before', before)
          ..add('op', op))
        .toString();
  }
}

class ChangeViewBuilder implements Builder<ChangeView, ChangeViewBuilder> {
  _$ChangeView? _$v;

  ListBuilder<String>? _after;
  ListBuilder<String> get after => _$this._after ??= ListBuilder<String>();
  set after(ListBuilder<String>? after) => _$this._after = after;

  ListBuilder<String>? _before;
  ListBuilder<String> get before => _$this._before ??= ListBuilder<String>();
  set before(ListBuilder<String>? before) => _$this._before = before;

  ChangeViewOpEnum? _op;
  ChangeViewOpEnum? get op => _$this._op;
  set op(ChangeViewOpEnum? op) => _$this._op = op;

  ChangeViewBuilder() {
    ChangeView._defaults(this);
  }

  ChangeViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _after = $v.after.toBuilder();
      _before = $v.before.toBuilder();
      _op = $v.op;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ChangeView other) {
    _$v = other as _$ChangeView;
  }

  @override
  void update(void Function(ChangeViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ChangeView build() => _build();

  _$ChangeView _build() {
    _$ChangeView _$result;
    try {
      _$result = _$v ??
          _$ChangeView._(
            after: after.build(),
            before: before.build(),
            op: BuiltValueNullFieldError.checkNotNull(op, r'ChangeView', 'op'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'after';
        after.build();
        _$failedField = 'before';
        before.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ChangeView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
