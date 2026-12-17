import 'package:built_collection/built_collection.dart';
import 'package:novelist_client/novelist_client.dart';

/// The tiers, in the order a person thinks of them.
const tierOrder = ['premium', 'standard', 'economy', 'local'];

/// Formats the server accepts, mirrored so a form can say what is wrong before asking.
final _rate = RegExp(r'^(?:0|[1-9][0-9]{0,5})(?:\.[0-9]{1,6})?$');
final _batch = RegExp(r'^(?:1(?:\.0{1,6})?|0\.[0-9]{0,5}[1-9])$');
final _space = RegExp(r'[\s\u0000-\u001f\u007f-\u009f]');

int _next = 0;

/// What can be wrong with one field of an entry, found without asking the
/// server. The server still decides everything that needs the whole
/// configuration (a missing price, an unreadable key, a tier nobody has).
enum EntryProblem {
  connection,
  modelName,
  priceRef,
  rate,
  bothRates,
  batch,
  dimension,
}

/// One model of a chain as it is being typed: text stays text until saved.
class EntryDraft {
  EntryDraft({
    this.providerId,
    this.model = '',
    this.priceRef = '',
    this.rateIn = '',
    this.rateOut = '',
    this.batch = '',
    this.reasoning,
    this.uncensored = false,
    this.prompted = false,
  }) : uid = _next++;

  factory EntryDraft.from(ModelEntry e) => EntryDraft(
    providerId: e.providerId,
    model: e.model,
    priceRef: e.priceRef ?? '',
    rateIn: e.inputUsdPerMtok ?? '',
    rateOut: e.outputUsdPerMtok ?? '',
    batch: e.batchCostFactor == '1' ? '' : (e.batchCostFactor ?? ''),
    reasoning: e.reasoningInOutput,
    uncensored: e.uncensored ?? false,
    prompted: e.structuredOutput == ModelEntryStructuredOutputEnum.prompted,
  );

  /// Tells two entries apart while they are moved, so each keeps its fields.
  final int uid;
  String? providerId;
  String model;
  String priceRef;
  String rateIn;
  String rateOut;
  String batch;
  bool? reasoning;
  bool uncensored;
  bool prompted;

  EntryDraft copy() => EntryDraft(
    providerId: providerId,
    model: model,
    priceRef: priceRef,
    rateIn: rateIn,
    rateOut: rateOut,
    batch: batch,
    reasoning: reasoning,
    uncensored: uncensored,
    prompted: prompted,
  );

  Set<EntryProblem> problems() {
    final found = <EntryProblem>{};
    if (providerId == null) found.add(EntryProblem.connection);
    if (model.isEmpty || model.length > 200 || _space.hasMatch(model)) {
      found.add(EntryProblem.modelName);
    }
    final ref = priceRef.trim();
    if (ref.isNotEmpty &&
        (ref.length > 200 ||
            _space.hasMatch(ref) ||
            !RegExp(r'^[^:]+:.+$').hasMatch(ref))) {
      found.add(EntryProblem.priceRef);
    }
    final a = rateIn.trim(), b = rateOut.trim();
    if (a.isNotEmpty && !_rate.hasMatch(a)) found.add(EntryProblem.rate);
    if (b.isNotEmpty && !_rate.hasMatch(b)) found.add(EntryProblem.rate);
    if ((a.isEmpty) != (b.isEmpty)) found.add(EntryProblem.bothRates);
    if (batch.trim().isNotEmpty && !_batch.hasMatch(batch.trim())) {
      found.add(EntryProblem.batch);
    }
    return found;
  }

  ModelEntry toEntry() => ModelEntry((b) {
    b
      ..providerId = providerId
      ..model = model
      ..priceRef = priceRef.trim().isEmpty ? null : priceRef.trim()
      ..inputUsdPerMtok = rateIn.trim().isEmpty ? null : rateIn.trim()
      ..outputUsdPerMtok = rateOut.trim().isEmpty ? null : rateOut.trim()
      ..batchCostFactor = batch.trim().isEmpty ? null : batch.trim()
      ..reasoningInOutput = reasoning
      ..uncensored = uncensored
      ..structuredOutput = prompted
          ? ModelEntryStructuredOutputEnum.prompted
          : ModelEntryStructuredOutputEnum.tool;
  });
}

class EmbeddingDraft {
  EmbeddingDraft({
    this.providerId,
    this.model = '',
    this.dimension = '1024',
    this.uncensored = false,
  });

  factory EmbeddingDraft.from(EmbeddingEntry e) => EmbeddingDraft(
    providerId: e.providerId,
    model: e.model,
    dimension: '${e.dimension ?? 1024}',
    uncensored: e.uncensored ?? false,
  );

  String? providerId;
  String model;
  String dimension;
  bool uncensored;

  Set<EntryProblem> problems() {
    final found = <EntryProblem>{};
    if (providerId == null) found.add(EntryProblem.connection);
    if (model.isEmpty || model.length > 200 || _space.hasMatch(model)) {
      found.add(EntryProblem.modelName);
    }
    final width = int.tryParse(dimension.trim());
    if (width == null || width < 1 || width > 65536) {
      found.add(EntryProblem.dimension);
    }
    return found;
  }

  EmbeddingEntry toEntry() => EmbeddingEntry((b) {
    b
      ..providerId = providerId
      ..model = model
      ..dimension = int.parse(dimension.trim())
      ..uncensored = uncensored;
  });
}

/// The whole model configuration as it is being edited.
class ModelsDraft {
  ModelsDraft({
    Map<String, List<EntryDraft>>? tiers,
    this.embedding,
    this.classifier,
  }) : tiers = tiers ?? {for (final t in tierOrder) t: <EntryDraft>[]};

  factory ModelsDraft.from(ModelsConfig? config) {
    final draft = ModelsDraft();
    if (config == null) return draft;
    for (final name in tierOrder) {
      final chain = config.tiers?[name];
      if (chain != null) {
        draft.tiers[name] = [for (final e in chain) EntryDraft.from(e)];
      }
    }
    if (config.embedding != null) {
      draft.embedding = EmbeddingDraft.from(config.embedding!);
    }
    if (config.classifier != null) {
      draft.classifier = EntryDraft.from(config.classifier!)..uncensored = true;
    }
    return draft;
  }

  final Map<String, List<EntryDraft>> tiers;
  EmbeddingDraft? embedding;
  EntryDraft? classifier;

  /// Whether any field is in a form the server would refuse outright.
  bool get hasProblems => [
    for (final chain in tiers.values)
      for (final e in chain) e.problems(),
    if (embedding != null) embedding!.problems(),
    if (classifier != null) classifier!.problems(),
  ].any((p) => p.isNotEmpty);

  /// The configuration to send. Only call when [hasProblems] is false.
  ModelsConfig toConfig() => ModelsConfig((b) {
    final chains = <String, BuiltList<ModelEntry>>{
      for (final e in tiers.entries)
        if (e.value.isNotEmpty)
          e.key: BuiltList<ModelEntry>([for (final x in e.value) x.toEntry()]),
    };
    b.tiers.replace(chains);
    b.embedding = embedding?.toEntry().toBuilder();
    b.classifier = classifier == null
        ? null
        : (classifier!.copy()..uncensored = true).toEntry().toBuilder();
  });
}
