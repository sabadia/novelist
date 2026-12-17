// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'novel_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const NovelCreateLanguageEnum _$novelCreateLanguageEnum_en =
    const NovelCreateLanguageEnum._('en');
const NovelCreateLanguageEnum _$novelCreateLanguageEnum_bn =
    const NovelCreateLanguageEnum._('bn');

NovelCreateLanguageEnum _$novelCreateLanguageEnumValueOf(String name) {
  switch (name) {
    case 'en':
      return _$novelCreateLanguageEnum_en;
    case 'bn':
      return _$novelCreateLanguageEnum_bn;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<NovelCreateLanguageEnum> _$novelCreateLanguageEnumValues =
    BuiltSet<NovelCreateLanguageEnum>(const <NovelCreateLanguageEnum>[
  _$novelCreateLanguageEnum_en,
  _$novelCreateLanguageEnum_bn,
]);

Serializer<NovelCreateLanguageEnum> _$novelCreateLanguageEnumSerializer =
    _$NovelCreateLanguageEnumSerializer();

class _$NovelCreateLanguageEnumSerializer
    implements PrimitiveSerializer<NovelCreateLanguageEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'en': 'en',
    'bn': 'bn',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'en': 'en',
    'bn': 'bn',
  };

  @override
  final Iterable<Type> types = const <Type>[NovelCreateLanguageEnum];
  @override
  final String wireName = 'NovelCreateLanguageEnum';

  @override
  Object serialize(Serializers serializers, NovelCreateLanguageEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  NovelCreateLanguageEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      NovelCreateLanguageEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$NovelCreate extends NovelCreate {
  @override
  final ContentProfile? content;
  @override
  final NovelCreateLanguageEnum language;
  @override
  final String? premise;
  @override
  final String? styleGuide;
  @override
  final String title;

  factory _$NovelCreate([void Function(NovelCreateBuilder)? updates]) =>
      (NovelCreateBuilder()..update(updates))._build();

  _$NovelCreate._(
      {this.content,
      required this.language,
      this.premise,
      this.styleGuide,
      required this.title})
      : super._();
  @override
  NovelCreate rebuild(void Function(NovelCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  NovelCreateBuilder toBuilder() => NovelCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is NovelCreate &&
        content == other.content &&
        language == other.language &&
        premise == other.premise &&
        styleGuide == other.styleGuide &&
        title == other.title;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, content.hashCode);
    _$hash = $jc(_$hash, language.hashCode);
    _$hash = $jc(_$hash, premise.hashCode);
    _$hash = $jc(_$hash, styleGuide.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'NovelCreate')
          ..add('content', content)
          ..add('language', language)
          ..add('premise', premise)
          ..add('styleGuide', styleGuide)
          ..add('title', title))
        .toString();
  }
}

class NovelCreateBuilder implements Builder<NovelCreate, NovelCreateBuilder> {
  _$NovelCreate? _$v;

  ContentProfileBuilder? _content;
  ContentProfileBuilder get content =>
      _$this._content ??= ContentProfileBuilder();
  set content(ContentProfileBuilder? content) => _$this._content = content;

  NovelCreateLanguageEnum? _language;
  NovelCreateLanguageEnum? get language => _$this._language;
  set language(NovelCreateLanguageEnum? language) =>
      _$this._language = language;

  String? _premise;
  String? get premise => _$this._premise;
  set premise(String? premise) => _$this._premise = premise;

  String? _styleGuide;
  String? get styleGuide => _$this._styleGuide;
  set styleGuide(String? styleGuide) => _$this._styleGuide = styleGuide;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  NovelCreateBuilder() {
    NovelCreate._defaults(this);
  }

  NovelCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _content = $v.content?.toBuilder();
      _language = $v.language;
      _premise = $v.premise;
      _styleGuide = $v.styleGuide;
      _title = $v.title;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(NovelCreate other) {
    _$v = other as _$NovelCreate;
  }

  @override
  void update(void Function(NovelCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  NovelCreate build() => _build();

  _$NovelCreate _build() {
    _$NovelCreate _$result;
    try {
      _$result = _$v ??
          _$NovelCreate._(
            content: _content?.build(),
            language: BuiltValueNullFieldError.checkNotNull(
                language, r'NovelCreate', 'language'),
            premise: premise,
            styleGuide: styleGuide,
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'NovelCreate', 'title'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'content';
        _content?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'NovelCreate', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
