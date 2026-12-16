// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diff_view.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DiffView extends DiffView {
  @override
  final String after;
  @override
  final String? before;
  @override
  final BuiltList<ChangeView> changes;
  @override
  final bool unchanged;
  @override
  final int wordsAdded;
  @override
  final int wordsRemoved;

  factory _$DiffView([void Function(DiffViewBuilder)? updates]) =>
      (DiffViewBuilder()..update(updates))._build();

  _$DiffView._(
      {required this.after,
      this.before,
      required this.changes,
      required this.unchanged,
      required this.wordsAdded,
      required this.wordsRemoved})
      : super._();
  @override
  DiffView rebuild(void Function(DiffViewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DiffViewBuilder toBuilder() => DiffViewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DiffView &&
        after == other.after &&
        before == other.before &&
        changes == other.changes &&
        unchanged == other.unchanged &&
        wordsAdded == other.wordsAdded &&
        wordsRemoved == other.wordsRemoved;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, after.hashCode);
    _$hash = $jc(_$hash, before.hashCode);
    _$hash = $jc(_$hash, changes.hashCode);
    _$hash = $jc(_$hash, unchanged.hashCode);
    _$hash = $jc(_$hash, wordsAdded.hashCode);
    _$hash = $jc(_$hash, wordsRemoved.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DiffView')
          ..add('after', after)
          ..add('before', before)
          ..add('changes', changes)
          ..add('unchanged', unchanged)
          ..add('wordsAdded', wordsAdded)
          ..add('wordsRemoved', wordsRemoved))
        .toString();
  }
}

class DiffViewBuilder implements Builder<DiffView, DiffViewBuilder> {
  _$DiffView? _$v;

  String? _after;
  String? get after => _$this._after;
  set after(String? after) => _$this._after = after;

  String? _before;
  String? get before => _$this._before;
  set before(String? before) => _$this._before = before;

  ListBuilder<ChangeView>? _changes;
  ListBuilder<ChangeView> get changes =>
      _$this._changes ??= ListBuilder<ChangeView>();
  set changes(ListBuilder<ChangeView>? changes) => _$this._changes = changes;

  bool? _unchanged;
  bool? get unchanged => _$this._unchanged;
  set unchanged(bool? unchanged) => _$this._unchanged = unchanged;

  int? _wordsAdded;
  int? get wordsAdded => _$this._wordsAdded;
  set wordsAdded(int? wordsAdded) => _$this._wordsAdded = wordsAdded;

  int? _wordsRemoved;
  int? get wordsRemoved => _$this._wordsRemoved;
  set wordsRemoved(int? wordsRemoved) => _$this._wordsRemoved = wordsRemoved;

  DiffViewBuilder() {
    DiffView._defaults(this);
  }

  DiffViewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _after = $v.after;
      _before = $v.before;
      _changes = $v.changes.toBuilder();
      _unchanged = $v.unchanged;
      _wordsAdded = $v.wordsAdded;
      _wordsRemoved = $v.wordsRemoved;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DiffView other) {
    _$v = other as _$DiffView;
  }

  @override
  void update(void Function(DiffViewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DiffView build() => _build();

  _$DiffView _build() {
    _$DiffView _$result;
    try {
      _$result = _$v ??
          _$DiffView._(
            after: BuiltValueNullFieldError.checkNotNull(
                after, r'DiffView', 'after'),
            before: before,
            changes: changes.build(),
            unchanged: BuiltValueNullFieldError.checkNotNull(
                unchanged, r'DiffView', 'unchanged'),
            wordsAdded: BuiltValueNullFieldError.checkNotNull(
                wordsAdded, r'DiffView', 'wordsAdded'),
            wordsRemoved: BuiltValueNullFieldError.checkNotNull(
                wordsRemoved, r'DiffView', 'wordsRemoved'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'changes';
        changes.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'DiffView', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
