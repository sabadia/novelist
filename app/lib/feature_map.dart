/// Every operation of the API and where the app shows it. A test compares this
/// with `openapi/openapi.json`, so an operation cannot be added without
/// deciding where it appears, and nothing stays invisible by accident.
library;

enum FeatureStatus {
  /// The app can do it today; [FeatureEntry.file] names the code.
  built,

  /// Not yet; [FeatureEntry.issue] is the tracked work.
  planned,

  /// Made for an outside LLM agent (ADR 0013), not for a person: the app does not show it.
  forAgents,
}

class FeatureEntry {
  const FeatureEntry({
    required this.area,
    required this.status,
    required this.issue,
    this.file,
  });

  /// The screen or area of the app that offers the operation.
  final String area;
  final FeatureStatus status;

  /// The GitHub issue that builds (or built) it.
  final int issue;

  /// For a built feature: a file that implements it, relative to `app/`.
  final String? file;
}

const featureMap = <String, FeatureEntry>{
  'admin.get_models_config': FeatureEntry(
    area: 'Models',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/models_repository.dart',
  ),
  'admin.put_models_config': FeatureEntry(
    area: 'Models',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/models_repository.dart',
  ),
  'admin.delete_models_config': FeatureEntry(
    area: 'Models',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/models_repository.dart',
  ),
  'admin.validate_config': FeatureEntry(
    area: 'Models',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/models_repository.dart',
  ),
  'admin.import_models': FeatureEntry(
    area: 'Models',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/models_repository.dart',
  ),
  'admin.get_system': FeatureEntry(
    area: 'Limits',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/models_repository.dart',
  ),
  'admin.put_system': FeatureEntry(
    area: 'Limits',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/models_repository.dart',
  ),
  'admin.list_providers': FeatureEntry(
    area: 'Providers',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/providers_repository.dart',
  ),
  'admin.create_provider': FeatureEntry(
    area: 'Providers',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/providers_repository.dart',
  ),
  // Not called: the list shows everything this returns.
  'admin.get_provider': FeatureEntry(
    area: 'Providers',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/providers_repository.dart',
  ),
  'admin.patch_provider': FeatureEntry(
    area: 'Providers',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/providers_repository.dart',
  ),
  'admin.delete_provider': FeatureEntry(
    area: 'Providers',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/providers_repository.dart',
  ),
  'admin.set_provider_key': FeatureEntry(
    area: 'Providers',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/providers_repository.dart',
  ),
  'admin.clear_provider_key': FeatureEntry(
    area: 'Providers',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/providers_repository.dart',
  ),
  'admin.secret_store_status': FeatureEntry(
    area: 'Providers',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/providers_repository.dart',
  ),
  'admin.list_audit': FeatureEntry(
    area: 'Changes',
    status: FeatureStatus.built,
    issue: 255,
    file: 'lib/features/admin/providers_repository.dart',
  ),
  'server.worker_status': FeatureEntry(
    area: 'Worker status',
    status: FeatureStatus.built,
    issue: 241,
    file: 'lib/features/jobs/jobs_repository.dart',
  ),
  'bible.create_entity': FeatureEntry(
    area: 'Story bible',
    status: FeatureStatus.built,
    issue: 246,
    file: 'lib/features/bible/bible_repository.dart',
  ),
  'bible.delete_entity': FeatureEntry(
    area: 'Story bible',
    status: FeatureStatus.built,
    issue: 246,
    file: 'lib/features/bible/bible_repository.dart',
  ),
  'bible.get_arcs': FeatureEntry(
    area: 'Story bible',
    status: FeatureStatus.built,
    issue: 246,
    file: 'lib/features/bible/bible_repository.dart',
  ),
  'bible.get_entity': FeatureEntry(
    area: 'Story bible',
    status: FeatureStatus.built,
    issue: 246,
    file: 'lib/features/bible/bible_repository.dart',
  ),
  'bible.get_rules': FeatureEntry(
    area: 'Story bible',
    status: FeatureStatus.built,
    issue: 246,
    file: 'lib/features/bible/bible_repository.dart',
  ),
  'bible.list_entities': FeatureEntry(
    area: 'Story bible',
    status: FeatureStatus.built,
    issue: 246,
    file: 'lib/features/bible/bible_repository.dart',
  ),
  'bible.patch_entity': FeatureEntry(
    area: 'Story bible',
    status: FeatureStatus.built,
    issue: 246,
    file: 'lib/features/bible/bible_repository.dart',
  ),
  'bible.put_arcs': FeatureEntry(
    area: 'Story bible',
    status: FeatureStatus.built,
    issue: 246,
    file: 'lib/features/bible/bible_repository.dart',
  ),
  'bible.put_rules': FeatureEntry(
    area: 'Story bible',
    status: FeatureStatus.built,
    issue: 246,
    file: 'lib/features/bible/bible_repository.dart',
  ),
  'branches.fork_branch': FeatureEntry(
    area: 'Branches',
    status: FeatureStatus.built,
    issue: 250,
    file: 'lib/features/branches/branches_repository.dart',
  ),
  // Not called: the branch list shows everything this returns.
  'branches.get_branch': FeatureEntry(
    area: 'Branches',
    status: FeatureStatus.built,
    issue: 250,
    file: 'lib/features/branches/branches_repository.dart',
  ),
  'branches.list_branches': FeatureEntry(
    area: 'Branches',
    status: FeatureStatus.built,
    issue: 250,
    file: 'lib/features/branches/branches_repository.dart',
  ),
  'canon.add_assertion': FeatureEntry(
    area: 'Canon explorer',
    status: FeatureStatus.built,
    issue: 248,
    file: 'lib/features/canon/canon_repository.dart',
  ),
  'canon.close_assertion': FeatureEntry(
    area: 'Canon explorer',
    status: FeatureStatus.built,
    issue: 248,
    file: 'lib/features/canon/canon_repository.dart',
  ),
  'canon.get_assertion': FeatureEntry(
    area: 'Canon explorer',
    status: FeatureStatus.built,
    issue: 248,
    file: 'lib/features/canon/canon_repository.dart',
  ),
  'canon.retract_assertion': FeatureEntry(
    area: 'Canon explorer',
    status: FeatureStatus.built,
    issue: 248,
    file: 'lib/features/canon/canon_repository.dart',
  ),
  'canon.search_canon': FeatureEntry(
    area: 'Canon explorer',
    status: FeatureStatus.built,
    issue: 248,
    file: 'lib/features/canon/canon_repository.dart',
  ),
  'exports.download_export': FeatureEntry(
    area: 'Exports',
    status: FeatureStatus.built,
    issue: 251,
    file: 'lib/features/exports/exports_repository.dart',
  ),
  // Not called: the export list shows everything this returns.
  'exports.get_export': FeatureEntry(
    area: 'Exports',
    status: FeatureStatus.built,
    issue: 251,
    file: 'lib/features/exports/exports_repository.dart',
  ),
  'exports.list_exports': FeatureEntry(
    area: 'Exports',
    status: FeatureStatus.built,
    issue: 251,
    file: 'lib/features/exports/exports_repository.dart',
  ),
  'health.healthz': FeatureEntry(
    area: 'Connection check',
    status: FeatureStatus.built,
    issue: 228,
    file: 'lib/features/auth/server_check.dart',
  ),
  'health.readyz': FeatureEntry(
    area: 'Connection check',
    status: FeatureStatus.built,
    issue: 228,
    file: 'lib/features/auth/server_check.dart',
  ),
  'impact.dismiss': FeatureEntry(
    area: 'Impact and repairs',
    status: FeatureStatus.built,
    issue: 249,
    file: 'lib/features/review/review_repository.dart',
  ),
  'impact.get_impact': FeatureEntry(
    area: 'Impact and repairs',
    status: FeatureStatus.built,
    issue: 249,
    file: 'lib/features/review/review_repository.dart',
  ),
  'jobs.approve_job': FeatureEntry(
    area: 'Jobs',
    status: FeatureStatus.built,
    issue: 241,
    file: 'lib/features/jobs/jobs_repository.dart',
  ),
  'jobs.cancel_job': FeatureEntry(
    area: 'Jobs',
    status: FeatureStatus.built,
    issue: 241,
    file: 'lib/features/jobs/jobs_repository.dart',
  ),
  'jobs.get_job': FeatureEntry(
    area: 'Jobs',
    status: FeatureStatus.built,
    issue: 241,
    file: 'lib/features/jobs/jobs_repository.dart',
  ),
  'jobs.list_events': FeatureEntry(
    area: 'Jobs',
    status: FeatureStatus.built,
    issue: 241,
    file: 'lib/features/jobs/jobs_repository.dart',
  ),
  'jobs.list_jobs': FeatureEntry(
    area: 'Job history',
    status: FeatureStatus.built,
    issue: 244,
    file: 'lib/features/jobs/job_history.dart',
  ),
  'jobs.resume_job': FeatureEntry(
    area: 'Jobs',
    status: FeatureStatus.built,
    issue: 241,
    file: 'lib/features/jobs/jobs_repository.dart',
  ),
  'jobs.set_budget': FeatureEntry(
    area: 'Jobs',
    status: FeatureStatus.built,
    issue: 241,
    file: 'lib/features/jobs/jobs_repository.dart',
  ),
  'jobs.start_export': FeatureEntry(
    area: 'Exports',
    status: FeatureStatus.built,
    issue: 251,
    file: 'lib/features/exports/exports_repository.dart',
  ),
  'jobs.start_generate': FeatureEntry(
    area: 'Generate and live jobs',
    status: FeatureStatus.built,
    issue: 242,
    file: 'lib/features/jobs/jobs_repository.dart',
  ),
  'jobs.start_repair': FeatureEntry(
    area: 'Impact and repairs',
    status: FeatureStatus.built,
    issue: 249,
    file: 'lib/features/review/review_repository.dart',
  ),
  'jobs.start_revise': FeatureEntry(
    area: 'Revisions and diff',
    status: FeatureStatus.built,
    issue: 239,
    file: 'lib/features/manuscript/manuscript_repository.dart',
  ),
  'jobs.start_setup': FeatureEntry(
    area: 'Setup',
    status: FeatureStatus.built,
    issue: 241,
    file: 'lib/features/jobs/jobs_repository.dart',
  ),
  'jobs.stream_events': FeatureEntry(
    area: 'Jobs',
    status: FeatureStatus.built,
    issue: 241,
    file: 'lib/features/jobs/jobs_repository.dart',
  ),
  'manuscript.create_chapter': FeatureEntry(
    area: 'Outline',
    status: FeatureStatus.built,
    issue: 236,
    file: 'lib/features/manuscript/manuscript_repository.dart',
  ),
  'manuscript.create_scene': FeatureEntry(
    area: 'Outline',
    status: FeatureStatus.built,
    issue: 236,
    file: 'lib/features/manuscript/manuscript_repository.dart',
  ),
  'manuscript.get_chapter': FeatureEntry(
    area: 'Outline',
    status: FeatureStatus.planned,
    issue: 236,
  ),
  'manuscript.get_diff': FeatureEntry(
    area: 'Revisions and diff',
    status: FeatureStatus.built,
    issue: 239,
    file: 'lib/features/manuscript/manuscript_repository.dart',
  ),
  'manuscript.get_outline': FeatureEntry(
    area: 'Outline',
    status: FeatureStatus.built,
    issue: 236,
    file: 'lib/features/manuscript/manuscript_repository.dart',
  ),
  'manuscript.get_revision': FeatureEntry(
    area: 'Revisions and diff',
    status: FeatureStatus.built,
    issue: 239,
    file: 'lib/features/manuscript/manuscript_repository.dart',
  ),
  'manuscript.get_scene': FeatureEntry(
    area: 'Outline',
    status: FeatureStatus.planned,
    issue: 236,
  ),
  'manuscript.get_text': FeatureEntry(
    area: 'Reader',
    status: FeatureStatus.built,
    issue: 237,
    file: 'lib/features/manuscript/manuscript_repository.dart',
  ),
  'manuscript.list_revisions': FeatureEntry(
    area: 'Revisions and diff',
    status: FeatureStatus.built,
    issue: 239,
    file: 'lib/features/manuscript/manuscript_repository.dart',
  ),
  'manuscript.patch_chapter': FeatureEntry(
    area: 'Outline',
    status: FeatureStatus.built,
    issue: 236,
    file: 'lib/features/manuscript/manuscript_repository.dart',
  ),
  'manuscript.patch_scene': FeatureEntry(
    area: 'Outline',
    status: FeatureStatus.built,
    issue: 236,
    file: 'lib/features/manuscript/manuscript_repository.dart',
  ),
  'manuscript.put_text': FeatureEntry(
    area: 'Scene editor',
    status: FeatureStatus.built,
    issue: 238,
    file: 'lib/features/manuscript/manuscript_repository.dart',
  ),
  'novels.create_novel': FeatureEntry(
    area: 'Novels',
    status: FeatureStatus.built,
    issue: 235,
    file: 'lib/features/novels/novels_repository.dart',
  ),
  'novels.delete_novel': FeatureEntry(
    area: 'Novels',
    status: FeatureStatus.built,
    issue: 235,
    file: 'lib/features/novels/novels_repository.dart',
  ),
  'novels.get_novel': FeatureEntry(
    area: 'Novels',
    status: FeatureStatus.built,
    issue: 235,
    file: 'lib/features/novels/novels_repository.dart',
  ),
  'novels.list_novels': FeatureEntry(
    area: 'Novels',
    status: FeatureStatus.built,
    issue: 235,
    file: 'lib/features/novels/novels_repository.dart',
  ),
  'novels.patch_novel': FeatureEntry(
    area: 'Novels',
    status: FeatureStatus.built,
    issue: 235,
    file: 'lib/features/novels/novels_repository.dart',
  ),
  'repairs.approve': FeatureEntry(
    area: 'Impact and repairs',
    status: FeatureStatus.built,
    issue: 249,
    file: 'lib/features/review/review_repository.dart',
  ),
  'repairs.get_repair': FeatureEntry(
    area: 'Impact and repairs',
    status: FeatureStatus.built,
    issue: 249,
    file: 'lib/features/review/review_repository.dart',
  ),
  'repairs.list_repairs': FeatureEntry(
    area: 'Impact and repairs',
    status: FeatureStatus.built,
    issue: 249,
    file: 'lib/features/review/review_repository.dart',
  ),
  'repairs.reject': FeatureEntry(
    area: 'Impact and repairs',
    status: FeatureStatus.built,
    issue: 249,
    file: 'lib/features/review/review_repository.dart',
  ),
  'server.info': FeatureEntry(
    area: 'Connection check',
    status: FeatureStatus.built,
    issue: 228,
    file: 'lib/features/auth/server_check.dart',
  ),
  'story.create_foreshadow': FeatureEntry(
    area: 'Threads and foreshadowing',
    status: FeatureStatus.built,
    issue: 247,
    file: 'lib/features/bible/story_repository.dart',
  ),
  'story.create_thread': FeatureEntry(
    area: 'Threads and foreshadowing',
    status: FeatureStatus.built,
    issue: 247,
    file: 'lib/features/bible/story_repository.dart',
  ),
  'story.delete_foreshadow': FeatureEntry(
    area: 'Threads and foreshadowing',
    status: FeatureStatus.built,
    issue: 247,
    file: 'lib/features/bible/story_repository.dart',
  ),
  'story.delete_thread': FeatureEntry(
    area: 'Threads and foreshadowing',
    status: FeatureStatus.built,
    issue: 247,
    file: 'lib/features/bible/story_repository.dart',
  ),
  'story.list_foreshadow': FeatureEntry(
    area: 'Threads and foreshadowing',
    status: FeatureStatus.built,
    issue: 247,
    file: 'lib/features/bible/story_repository.dart',
  ),
  'story.list_thread': FeatureEntry(
    area: 'Threads and foreshadowing',
    status: FeatureStatus.built,
    issue: 247,
    file: 'lib/features/bible/story_repository.dart',
  ),
  'story.resolve_foreshadow': FeatureEntry(
    area: 'Threads and foreshadowing',
    status: FeatureStatus.built,
    issue: 247,
    file: 'lib/features/bible/story_repository.dart',
  ),
  'story.resolve_thread': FeatureEntry(
    area: 'Threads and foreshadowing',
    status: FeatureStatus.built,
    issue: 247,
    file: 'lib/features/bible/story_repository.dart',
  ),
  'tokens.create_pairing': FeatureEntry(
    area: 'Access',
    status: FeatureStatus.built,
    issue: 256,
    file: 'lib/features/admin/tokens_repository.dart',
  ),
  'tokens.create_token': FeatureEntry(
    area: 'Access',
    status: FeatureStatus.built,
    issue: 256,
    file: 'lib/features/admin/tokens_repository.dart',
  ),
  // Not called: the token list shows everything this returns.
  'tokens.get_token': FeatureEntry(
    area: 'Access',
    status: FeatureStatus.built,
    issue: 256,
    file: 'lib/features/admin/tokens_repository.dart',
  ),
  'tokens.set_adult_content': FeatureEntry(
    area: 'Access',
    status: FeatureStatus.built,
    issue: 256,
    file: 'lib/features/admin/tokens_repository.dart',
  ),
  'tokens.grant_novel': FeatureEntry(
    area: 'Access',
    status: FeatureStatus.built,
    issue: 256,
    file: 'lib/features/admin/tokens_repository.dart',
  ),
  'tokens.list_tokens': FeatureEntry(
    area: 'Access',
    status: FeatureStatus.built,
    issue: 256,
    file: 'lib/features/admin/tokens_repository.dart',
  ),
  'tokens.me': FeatureEntry(
    area: 'Sign-in',
    status: FeatureStatus.built,
    issue: 229,
    file: 'lib/features/auth/session.dart',
  ),
  'tokens.redeem_pairing': FeatureEntry(
    area: 'Sign-in',
    status: FeatureStatus.built,
    issue: 229,
    file: 'lib/features/auth/session.dart',
  ),
  'tokens.revoke_token': FeatureEntry(
    area: 'Access',
    status: FeatureStatus.built,
    issue: 256,
    file: 'lib/features/admin/tokens_repository.dart',
  ),
  'tokens.ungrant_novel': FeatureEntry(
    area: 'Access',
    status: FeatureStatus.built,
    issue: 256,
    file: 'lib/features/admin/tokens_repository.dart',
  ),
  'usage.get_models': FeatureEntry(
    area: 'Spend and models',
    status: FeatureStatus.built,
    issue: 243,
    file: 'lib/features/spend/spend_repository.dart',
  ),
  'usage.get_settings': FeatureEntry(
    area: 'Spend and models',
    status: FeatureStatus.built,
    issue: 243,
    file: 'lib/features/spend/spend_repository.dart',
  ),
  'usage.job_usage': FeatureEntry(
    area: 'Jobs',
    status: FeatureStatus.built,
    issue: 241,
    file: 'lib/features/jobs/jobs_repository.dart',
  ),
  'usage.novel_usage': FeatureEntry(
    area: 'Spend and models',
    status: FeatureStatus.built,
    issue: 243,
    file: 'lib/features/spend/spend_repository.dart',
  ),
  'usage.put_settings': FeatureEntry(
    area: 'Spend and models',
    status: FeatureStatus.built,
    issue: 243,
    file: 'lib/features/spend/spend_repository.dart',
  ),
  'agent.build_context': FeatureEntry(
    area: 'Outside agents',
    status: FeatureStatus.forAgents,
    issue: 391,
  ),
  'agent.check_scene': FeatureEntry(
    area: 'Outside agents',
    status: FeatureStatus.forAgents,
    issue: 391,
  ),
  'agent.commit_scene': FeatureEntry(
    area: 'Outside agents',
    status: FeatureStatus.forAgents,
    issue: 391,
  ),
  'agent.get_playbook': FeatureEntry(
    area: 'Outside agents',
    status: FeatureStatus.forAgents,
    issue: 391,
  ),
  'agent.get_repair_brief': FeatureEntry(
    area: 'Outside agents',
    status: FeatureStatus.forAgents,
    issue: 391,
  ),
  'agent.get_scene_brief': FeatureEntry(
    area: 'Outside agents',
    status: FeatureStatus.forAgents,
    issue: 391,
  ),
  'agent.put_chapter_summary': FeatureEntry(
    area: 'Outside agents',
    status: FeatureStatus.forAgents,
    issue: 391,
  ),
  'agent.recall_passages': FeatureEntry(
    area: 'Outside agents',
    status: FeatureStatus.forAgents,
    issue: 391,
  ),
  'agent.submit_bible': FeatureEntry(
    area: 'Outside agents',
    status: FeatureStatus.forAgents,
    issue: 391,
  ),
  'agent.submit_outline': FeatureEntry(
    area: 'Outside agents',
    status: FeatureStatus.forAgents,
    issue: 391,
  ),
};
