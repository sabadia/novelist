import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/novelist_client.dart';

const ratings = ['general', 'mature', 'explicit'];
const genres = ['literary', 'erotica'];
const forms = ['novel', 'serial', 'one_shot'];
const lanes = [
  'household',
  'step_family',
  'blood_relation',
  'non_consent',
  'power_play',
  'group',
  'swap',
  'exhibition',
];
const dialogueFormats = ['quoted', 'script'];

/// The dialects each language may use; the server drops one of the other
/// language rather than refuse it, so the form only offers these.
List<String> dialectsFor(String language) =>
    language == 'bn' ? ['bn_bd', 'bn_kolkata'] : ['en'];

/// Why a field of the content cannot be sent.
enum ContentFault { minAge, words }

/// What the novel form holds about content, as it is typed.
class ContentDraft {
  const ContentDraft({
    this.genre = 'literary',
    this.rating = 'general',
    this.form = 'novel',
    this.lanes = const {},
    this.dialect,
    this.dialogueFormat = 'quoted',
    this.minAge = '18',
    this.wordsLow = '',
    this.wordsHigh = '',
  });

  /// What the server holds, with the age and chapter length as text to edit.
  factory ContentDraft.from(ContentProfile c) => ContentDraft(
    genre: c.genre?.name == 'erotica' ? 'erotica' : 'literary',
    rating: _wire(c.rating?.name),
    form: _form(c.form?.name),
    lanes: {for (final l in c.lanes ?? BuiltList<Lane>()) _laneWire(l)},
    dialect: _dialect(c.dialect),
    dialogueFormat: c.dialogueFormat == DialogueFormat.script
        ? 'script'
        : 'quoted',
    minAge: '${c.minAge ?? 18}',
    wordsLow: c.chapterWords == null ? '' : '${c.chapterWords!.low}',
    wordsHigh: c.chapterWords == null ? '' : '${c.chapterWords!.high}',
  );

  final String genre;
  final String rating;
  final String form;
  final Set<String> lanes;
  final String? dialect;
  final String dialogueFormat;
  final String minAge;
  final String wordsLow;
  final String wordsHigh;

  bool get explicit => rating == 'explicit';

  /// Whether every field is what a plain novel has, so nothing need be sent.
  bool get isPlain =>
      genre == 'literary' &&
      rating == 'general' &&
      form == 'novel' &&
      lanes.isEmpty &&
      dialect == null &&
      dialogueFormat == 'quoted' &&
      minAge.trim() == '18' &&
      wordsLow.trim().isEmpty &&
      wordsHigh.trim().isEmpty;

  /// Whether [other] says the same, ignoring spaces around numbers.
  bool sameAs(ContentDraft other) =>
      genre == other.genre &&
      rating == other.rating &&
      form == other.form &&
      lanes.length == other.lanes.length &&
      lanes.containsAll(other.lanes) &&
      dialect == other.dialect &&
      dialogueFormat == other.dialogueFormat &&
      minAge.trim() == other.minAge.trim() &&
      wordsLow.trim() == other.wordsLow.trim() &&
      wordsHigh.trim() == other.wordsHigh.trim();

  ContentDraft copyWith({
    String? genre,
    String? rating,
    String? form,
    Set<String>? lanes,
    String? Function()? dialect,
    String? dialogueFormat,
    String? minAge,
    String? wordsLow,
    String? wordsHigh,
  }) => ContentDraft(
    genre: genre ?? this.genre,
    rating: rating ?? this.rating,
    form: form ?? this.form,
    lanes: lanes ?? this.lanes,
    dialect: dialect == null ? this.dialect : dialect(),
    dialogueFormat: dialogueFormat ?? this.dialogueFormat,
    minAge: minAge ?? this.minAge,
    wordsLow: wordsLow ?? this.wordsLow,
    wordsHigh: wordsHigh ?? this.wordsHigh,
  );

  int? get _age => int.tryParse(minAge.trim());

  /// What cannot be sent, found without asking the server.
  Set<ContentFault> faults() {
    final found = <ContentFault>{};
    final age = _age;
    if (age == null || age < 18 || age > 99) found.add(ContentFault.minAge);
    final low = wordsLow.trim(), high = wordsHigh.trim();
    if (low.isNotEmpty || high.isNotEmpty) {
      final a = int.tryParse(low), b = int.tryParse(high);
      if (a == null ||
          b == null ||
          a < 1 ||
          b < 1 ||
          a > 100000 ||
          b > 100000) {
        found.add(ContentFault.words);
      }
    }
    return found;
  }

  /// The profile to send. Only call when [faults] is empty.
  ContentProfile toProfile({required String language}) => ContentProfile((b) {
    b
      ..genre = genre == 'erotica' ? Genre.erotica : Genre.literary
      ..rating = switch (rating) {
        'explicit' => Rating.explicit,
        'mature' => Rating.mature,
        _ => Rating.general,
      }
      ..form = switch (form) {
        'serial' => Form.serial,
        'one_shot' => Form.oneShot,
        _ => Form.novel,
      }
      ..dialogueFormat = dialogueFormat == 'script'
          ? DialogueFormat.script
          : DialogueFormat.quoted
      ..minAge = _age;
    b.lanes.replace([for (final l in lanes) _lane(l)]);
    final d = dialect;
    b.dialect = d != null && dialectsFor(language).contains(d)
        ? _dialectEnum(d)
        : null;
    final low = int.tryParse(wordsLow.trim());
    final high = int.tryParse(wordsHigh.trim());
    b.chapterWords = low == null || high == null
        ? null
        : (WordRangeBuilder()
            ..low = low
            ..high = high);
  });
}

String _wire(String? name) =>
    const {'general', 'mature', 'explicit'}.contains(name) ? name! : 'general';

String _form(String? name) => switch (name) {
  'serial' => 'serial',
  'oneShot' => 'one_shot',
  _ => 'novel',
};

String _laneWire(Lane l) => switch (l.name) {
  'stepFamily' => 'step_family',
  'bloodRelation' => 'blood_relation',
  'nonConsent' => 'non_consent',
  'powerPlay' => 'power_play',
  final n => n,
};

Lane _lane(String wire) => switch (wire) {
  'step_family' => Lane.stepFamily,
  'blood_relation' => Lane.bloodRelation,
  'non_consent' => Lane.nonConsent,
  'power_play' => Lane.powerPlay,
  'household' => Lane.household,
  'group' => Lane.group,
  'swap' => Lane.swap,
  _ => Lane.exhibition,
};

String? _dialect(Dialect? d) => switch (d?.name) {
  'bnBd' => 'bn_bd',
  'bnKolkata' => 'bn_kolkata',
  'en' => 'en',
  _ => null,
};

Dialect _dialectEnum(String wire) => switch (wire) {
  'bn_bd' => Dialect.bnBd,
  'bn_kolkata' => Dialect.bnKolkata,
  _ => Dialect.en,
};
