// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'issue_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const IssueViewSeverityEnum _$issueViewSeverityEnum_error =
    const IssueViewSeverityEnum._('error');
const IssueViewSeverityEnum _$issueViewSeverityEnum_warning =
    const IssueViewSeverityEnum._('warning');
const IssueViewSeverityEnum _$issueViewSeverityEnum_info =
    const IssueViewSeverityEnum._('info');

IssueViewSeverityEnum _$issueViewSeverityEnumValueOf(String name) {
  switch (name) {
    case 'error':
      return _$issueViewSeverityEnum_error;
    case 'warning':
      return _$issueViewSeverityEnum_warning;
    case 'info':
      return _$issueViewSeverityEnum_info;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<IssueViewSeverityEnum> _$issueViewSeverityEnumValues =
    BuiltSet<IssueViewSeverityEnum>(const <IssueViewSeverityEnum>[
  _$issueViewSeverityEnum_error,
  _$issueViewSeverityEnum_warning,
  _$issueViewSeverityEnum_info,
]);

Serializer<IssueViewSeverityEnum> _$issueViewSeverityEnumSerializer =
    _$IssueViewSeverityEnumSerializer();

class _$IssueViewSeverityEnumSerializer
    implements PrimitiveSerializer<IssueViewSeverityEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'error': 'error',
    'warning': 'warning',
    'info': 'info',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'error': 'error',
    'warning': 'warning',
    'info': 'info',
  };

  @override
  final Iterable<Type> types = const <Type>[IssueViewSeverityEnum];
  @override
  final String wireName = 'IssueViewSeverityEnum';

  @override
  Object serialize(Serializers serializers, IssueViewSeverityEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  IssueViewSeverityEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      IssueViewSeverityEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$IssueView extends IssueView {
  @override
  final String code;
  @override
  final String message;
  @override
  final String path;
  @override
  final IssueViewSeverityEnum severity;

  factory _$IssueView([void Function(IssueViewBuilder)? updates]) =>
      (IssueViewBuilder()..update(updates))._build();

  _$IssueView._(
      {required this.code,
      required this.message,
      required this.path,
      required this.severity})
      : super._();
  @override
  IssueView rebuild(void Function(IssueViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IssueViewBuilder toBuilder() => IssueViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IssueView &&
        code == other.code &&
        message == other.message &&
        path == other.path &&
        severity == other.severity;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, path.hashCode);
    _$hash = $jc(_$hash, severity.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IssueView')
          ..add('code', code)
          ..add('message', message)
          ..add('path', path)
          ..add('severity', severity))
        .toString();
  }
}

class IssueViewBuilder implements Builder<IssueView, IssueViewBuilder> {
  _$IssueView? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  String? _path;
  String? get path => _$this._path;
  set path(String? path) => _$this._path = path;

  IssueViewSeverityEnum? _severity;
  IssueViewSeverityEnum? get severity => _$this._severity;
  set severity(IssueViewSeverityEnum? severity) => _$this._severity = severity;

  IssueViewBuilder() {
    IssueView._defaults(this);
  }

  IssueViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _message = $v.message;
      _path = $v.path;
      _severity = $v.severity;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IssueView other) {
    _$v = other as _$IssueView;
  }

  @override
  void update(void Function(IssueViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IssueView build() => _build();

  _$IssueView _build() {
    final _$result = _$v ??
        _$IssueView._(
          code:
              BuiltValueNullFieldError.checkNotNull(code, r'IssueView', 'code'),
          message: BuiltValueNullFieldError.checkNotNull(
              message, r'IssueView', 'message'),
          path:
              BuiltValueNullFieldError.checkNotNull(path, r'IssueView', 'path'),
          severity: BuiltValueNullFieldError.checkNotNull(
              severity, r'IssueView', 'severity'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
