/// A paragraph-level comparison of two texts, with the same rules as the
/// server's (`novelist/domain/diff.py`): paragraphs are blocks separated by
/// blank lines, and words are counted by whitespace. It is used where the
/// server cannot compare, such as the text being typed against the text
/// someone else saved.
library;

enum ChangeOp { equal, insert, delete, replace }

class TextChange {
  const TextChange(this.op, this.before, this.after);

  final ChangeOp op;
  final List<String> before;
  final List<String> after;
}

class TextDiff {
  const TextDiff(this.changes, this.wordsAdded, this.wordsRemoved);

  final List<TextChange> changes;
  final int wordsAdded;
  final int wordsRemoved;

  bool get identical => changes.every((c) => c.op == ChangeOp.equal);
}

/// Blocks separated by blank lines, with surrounding whitespace dropped.
List<String> paragraphsOf(String text) {
  final blocks = <String>[];
  final current = <String>[];
  for (final line in text.replaceAll('\r\n', '\n').split('\n')) {
    if (line.trim().isNotEmpty) {
      current.add(line.trimRight());
    } else if (current.isNotEmpty) {
      blocks.add(current.join('\n').trim());
      current.clear();
    }
  }
  if (current.isNotEmpty) blocks.add(current.join('\n').trim());
  return blocks;
}

/// Words by whitespace, which is exact enough in both Latin and Bengali script.
int wordCount(String text) =>
    text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

/// The longest common subsequence of [a] and [b] as matching index pairs.
List<(int, int)> _matches(List<String> a, List<String> b) {
  final table = List.generate(
    a.length + 1,
    (_) => List.filled(b.length + 1, 0),
  );
  for (var i = a.length - 1; i >= 0; i--) {
    for (var j = b.length - 1; j >= 0; j--) {
      table[i][j] = a[i] == b[j]
          ? table[i + 1][j + 1] + 1
          : (table[i + 1][j] >= table[i][j + 1]
                ? table[i + 1][j]
                : table[i][j + 1]);
    }
  }
  final pairs = <(int, int)>[];
  var i = 0;
  var j = 0;
  while (i < a.length && j < b.length) {
    if (a[i] == b[j]) {
      pairs.add((i, j));
      i++;
      j++;
    } else if (table[i + 1][j] >= table[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  return pairs;
}

/// How [after] differs from [before], by paragraph. A run of removed
/// paragraphs next to a run of added ones is one `replace`.
TextDiff diffText(String before, String after) {
  final a = paragraphsOf(before);
  final b = paragraphsOf(after);
  final changes = <TextChange>[];
  var added = 0;
  var removed = 0;

  void gap(int i1, int i2, int j1, int j2) {
    if (i1 == i2 && j1 == j2) return;
    final old = a.sublist(i1, i2);
    final now = b.sublist(j1, j2);
    final op = old.isEmpty
        ? ChangeOp.insert
        : now.isEmpty
        ? ChangeOp.delete
        : ChangeOp.replace;
    changes.add(TextChange(op, old, now));
    // Inside a changed block count words, so a one-word edit is not a paragraph.
    final oldWords = old
        .join(' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final newWords = now
        .join(' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final kept = _matches(oldWords, newWords).length;
    removed += oldWords.length - kept;
    added += newWords.length - kept;
  }

  var i = 0;
  var j = 0;
  for (final (mi, mj) in _matches(a, b)) {
    gap(i, mi, j, mj);
    changes.add(TextChange(ChangeOp.equal, [a[mi]], [b[mj]]));
    i = mi + 1;
    j = mj + 1;
  }
  gap(i, a.length, j, b.length);
  return TextDiff(_mergeEquals(changes), added, removed);
}

List<TextChange> _mergeEquals(List<TextChange> changes) {
  final merged = <TextChange>[];
  for (final change in changes) {
    final last = merged.isEmpty ? null : merged.last;
    if (last != null &&
        last.op == ChangeOp.equal &&
        change.op == ChangeOp.equal) {
      merged[merged.length - 1] = TextChange(
        ChangeOp.equal,
        [...last.before, ...change.before],
        [...last.after, ...change.after],
      );
    } else {
      merged.add(change);
    }
  }
  return merged;
}
