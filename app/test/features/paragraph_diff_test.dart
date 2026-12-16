import 'package:flutter_test/flutter_test.dart';
import 'package:novelist_app/core/format.dart';
import 'package:novelist_app/core/ids.dart';
import 'package:novelist_app/features/manuscript/paragraph_diff.dart';

List<String> ops(TextDiff d) => [for (final c in d.changes) c.op.name];

void main() {
  group('paragraphs', () {
    test(
      'blank lines separate, lines inside stay together, edges are trimmed',
      () {
        expect(paragraphsOf('a\nb\n\n  \nc\n\n\n'), ['a\nb', 'c']);
        expect(paragraphsOf('  \n\n'), isEmpty);
        expect(paragraphsOf('a\r\n\r\nb'), ['a', 'b']);
      },
    );

    test('Bangla paragraphs split the same way', () {
      expect(
        paragraphsOf('প্রথম অনুচ্ছেদ।\n\nদ্বিতীয় অনুচ্ছেদ।'),
        hasLength(2),
      );
    });

    test('words are counted by whitespace in both scripts', () {
      expect(wordCount('one two  three\nfour'), 4);
      expect(wordCount('সে ধীরে দরজা খুলল।'), 4);
      expect(wordCount('   '), 0);
    });
  });

  group('diffText follows the server rules', () {
    test('the same text is identical', () {
      final d = diffText('a\n\nb', 'a\n\nb');
      expect(d.identical, isTrue);
      expect(ops(d), ['equal']);
      expect(d.wordsAdded, 0);
      expect(d.wordsRemoved, 0);
    });

    test('an added paragraph is an insert', () {
      final d = diffText('a', 'a\n\nb c');
      expect(ops(d), ['equal', 'insert']);
      expect(d.wordsAdded, 2);
      expect(d.wordsRemoved, 0);
    });

    test('a removed paragraph is a delete', () {
      final d = diffText('a\n\nb c', 'a');
      expect(ops(d), ['equal', 'delete']);
      expect(d.wordsRemoved, 2);
    });

    test('a changed paragraph is a replace, and one word is one word', () {
      final d = diffText('the quick brown fox', 'the quick red fox');
      expect(ops(d), ['replace']);
      expect(d.wordsAdded, 1);
      expect(d.wordsRemoved, 1);
    });

    test('text from nothing is all inserted, to nothing all deleted', () {
      expect(ops(diffText('', 'x\n\ny')), ['insert']);
      expect(ops(diffText('x\n\ny', '')), ['delete']);
      expect(diffText('', '').identical, isTrue);
    });

    test('unchanged paragraphs around a change are kept as equal runs', () {
      final d = diffText('a\n\nb\n\nc', 'a\n\nB\n\nc');
      expect(ops(d), ['equal', 'replace', 'equal']);
      expect(d.changes.first.after, ['a']);
      expect(d.changes.last.after, ['c']);
    });

    test('moved text is shown as removed and added, never lost', () {
      final d = diffText('a\n\nb', 'b\n\na');
      final before = d.changes.expand((c) => c.before).toSet();
      final after = d.changes.expand((c) => c.after).toSet();
      expect(before, {'a', 'b'});
      expect(after, {'a', 'b'});
    });

    test('Bangla text diffs like any other', () {
      final d = diffText('সে এল।\n\nসে গেল।', 'সে এল।\n\nসে ফিরল।');
      expect(ops(d), ['equal', 'replace']);
    });
  });

  group('small helpers', () {
    test('spending limits follow the API pattern', () {
      for (final good in [
        '1',
        '1.50',
        '9999.999999',
        '0.000001',
        '0.5',
        '12',
      ]) {
        expect(isValidUsdLimit(good), isTrue, reason: good);
      }
      for (final bad in [
        '0',
        '0.0',
        '-1',
        '01',
        '1.1234567',
        '10000',
        'abc',
        '1,5',
        '',
        '0.0000001',
        '0.000000',
      ]) {
        expect(isValidUsdLimit(bad), isFalse, reason: bad);
      }
    });

    test('idempotency keys fit the server pattern and differ', () {
      final pattern = RegExp(r'^[A-Za-z0-9._:-]{1,128}$');
      final keys = {for (var i = 0; i < 50; i++) newIdempotencyKey()};
      expect(keys, hasLength(50));
      expect(keys.every(pattern.hasMatch), isTrue);
    });
  });
}
