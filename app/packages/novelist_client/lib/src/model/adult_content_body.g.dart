// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'adult_content_body.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdultContentBody extends AdultContentBody {
  @override
  final bool allowed;

  factory _$AdultContentBody(
          [void Function(AdultContentBodyBuilder)? updates]) =>
      (AdultContentBodyBuilder()..update(updates))._build();

  _$AdultContentBody._({required this.allowed}) : super._();
  @override
  AdultContentBody rebuild(void Function(AdultContentBodyBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdultContentBodyBuilder toBuilder() =>
      AdultContentBodyBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdultContentBody && allowed == other.allowed;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, allowed.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdultContentBody')
          ..add('allowed', allowed))
        .toString();
  }
}

class AdultContentBodyBuilder
    implements Builder<AdultContentBody, AdultContentBodyBuilder> {
  _$AdultContentBody? _$v;

  bool? _allowed;
  bool? get allowed => _$this._allowed;
  set allowed(bool? allowed) => _$this._allowed = allowed;

  AdultContentBodyBuilder() {
    AdultContentBody._defaults(this);
  }

  AdultContentBodyBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _allowed = $v.allowed;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdultContentBody other) {
    _$v = other as _$AdultContentBody;
  }

  @override
  void update(void Function(AdultContentBodyBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdultContentBody build() => _build();

  _$AdultContentBody _build() {
    final _$result = _$v ??
        _$AdultContentBody._(
          allowed: BuiltValueNullFieldError.checkNotNull(
              allowed, r'AdultContentBody', 'allowed'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
