import 'package:novelist_app/features/adult/content_draft.dart';
import 'package:novelist_app/features/novels/limits.dart';

/// What the novel form holds.
class NovelDraft {
  const NovelDraft({
    this.title = '',
    this.language = 'en',
    this.premise = '',
    this.styleGuide = '',
    this.content,
  });

  final String title;

  /// `en` or `bn`.
  final String language;
  final String premise;
  final String styleGuide;

  /// The content settings; null where the form does not offer them.
  final ContentDraft? content;
}

/// Why a field cannot be sent.
enum FieldFault { required, tooLong }

class FieldIssue {
  const FieldIssue(this.fault, {this.max = 0, this.count = 0});
  final FieldFault fault;
  final int max;
  final int count;
}

/// The problems with [draft], by field name (`title`, `premise`,
/// `style_guide`), using the server's own limits. A field not in the result
/// is fine. Length counts characters as the server does (Unicode code points,
/// not UTF-16 units), so a Bangla or emoji text is counted the same.
Map<String, FieldIssue> validateNovelDraft(NovelDraft draft, Limits limits) {
  final issues = <String, FieldIssue>{};
  void check(String field, String value, int max, {bool required = false}) {
    final count = value.runes.length;
    if (required && value.trim().isEmpty) {
      issues[field] = const FieldIssue(FieldFault.required);
    } else if (count > max) {
      issues[field] = FieldIssue(FieldFault.tooLong, max: max, count: count);
    }
  }

  check('title', draft.title, limits['title'], required: true);
  check('premise', draft.premise, limits['premise']);
  check('style_guide', draft.styleGuide, limits['style_guide']);
  return issues;
}
