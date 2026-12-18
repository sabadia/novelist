// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appearance.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Appearance extends Appearance {
  @override
  final bool? arrives;
  @override
  final String character;
  @override
  final bool? present;

  factory _$Appearance([void Function(AppearanceBuilder)? updates]) =>
      (AppearanceBuilder()..update(updates))._build();

  _$Appearance._({this.arrives, required this.character, this.present})
      : super._();
  @override
  Appearance rebuild(void Function(AppearanceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AppearanceBuilder toBuilder() => AppearanceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Appearance &&
        arrives == other.arrives &&
        character == other.character &&
        present == other.present;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, arrives.hashCode);
    _$hash = $jc(_$hash, character.hashCode);
    _$hash = $jc(_$hash, present.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Appearance')
          ..add('arrives', arrives)
          ..add('character', character)
          ..add('present', present))
        .toString();
  }
}

class AppearanceBuilder implements Builder<Appearance, AppearanceBuilder> {
  _$Appearance? _$v;

  bool? _arrives;
  bool? get arrives => _$this._arrives;
  set arrives(bool? arrives) => _$this._arrives = arrives;

  String? _character;
  String? get character => _$this._character;
  set character(String? character) => _$this._character = character;

  bool? _present;
  bool? get present => _$this._present;
  set present(bool? present) => _$this._present = present;

  AppearanceBuilder() {
    Appearance._defaults(this);
  }

  AppearanceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _arrives = $v.arrives;
      _character = $v.character;
      _present = $v.present;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Appearance other) {
    _$v = other as _$Appearance;
  }

  @override
  void update(void Function(AppearanceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Appearance build() => _build();

  _$Appearance _build() {
    final _$result = _$v ??
        _$Appearance._(
          arrives: arrives,
          character: BuiltValueNullFieldError.checkNotNull(
              character, r'Appearance', 'character'),
          present: present,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
