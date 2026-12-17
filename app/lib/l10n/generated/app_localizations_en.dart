// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Novelist';

  @override
  String get connectTitle => 'Connect to a server';

  @override
  String get connectIntro =>
      'Novelist runs on a server you control. Enter its address, then sign in.';

  @override
  String get serverAddress => 'Server address';

  @override
  String get serverAddressHint => 'https://novelist.example';

  @override
  String get serverNameLabel => 'Name (optional)';

  @override
  String get checkServer => 'Check server';

  @override
  String get checking => 'Checking…';

  @override
  String get savedServers => 'Saved servers';

  @override
  String get forgetServer => 'Forget this server';

  @override
  String get urlEmpty => 'Enter the server\'s address.';

  @override
  String get urlBadScheme =>
      'Use an address that starts with http:// or https://.';

  @override
  String get urlNoHost => 'The address has no server name in it.';

  @override
  String get urlMalformed => 'That is not a valid address.';

  @override
  String get urlInsecure =>
      'This address uses plain http. Your token and your writing would cross the network unencrypted. Use https unless the server is on your own network.';

  @override
  String checkOk(String version) {
    return 'Connected to Novelist $version.';
  }

  @override
  String get checkOkNoVersion =>
      'Connected. This server is older than 1.0.2 and did not report its version.';

  @override
  String checkNotReady(String reasons) {
    return 'The server is running but not ready: $reasons. Sign-in may fail until it is.';
  }

  @override
  String compatAppTooOld(String version) {
    return 'This server needs app version $version or newer. Update the app.';
  }

  @override
  String get compatAppNewer =>
      'This app is newer than the server knows. It may work, but update the server when you can.';

  @override
  String compatDifferentApi(String version) {
    return 'This server uses a different API version ($version), which this app cannot talk to.';
  }

  @override
  String get signInWithToken => 'Token';

  @override
  String get signInWithPairing => 'Pairing code';

  @override
  String get tokenLabel => 'Access token';

  @override
  String get tokenHint =>
      'Paste the token the server owner gave you (it starts with nvl_).';

  @override
  String get tokenEmpty => 'Paste a token.';

  @override
  String get pairingLabel => 'Pairing code';

  @override
  String get pairingHint =>
      'Ten letters and digits, like K7M2P-9QXDT. It works once, for ten minutes.';

  @override
  String get pairingEmpty => 'Enter the pairing code.';

  @override
  String get pairingShape => 'A pairing code is ten letters and digits.';

  @override
  String get rememberOnDevice => 'Remember me on this device';

  @override
  String get rememberWebWarning =>
      'In a browser the saved token is only lightly protected. Leave this off on a shared computer.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get signOut => 'Sign out';

  @override
  String get signedOutTokenRejected =>
      'The server no longer accepts your token. It may have been revoked or expired. Sign in again.';

  @override
  String signedOutServerUnavailable(String server) {
    return 'Could not reach $server to sign you in. Your token is still saved.';
  }

  @override
  String get retry => 'Try again';

  @override
  String requestId(String id) {
    return 'Request id: $id';
  }

  @override
  String get errUnreachable =>
      'Cannot reach the server. Check the address, that the server is running, and your network.';

  @override
  String get errTimeout => 'The server took too long to answer.';

  @override
  String get errCertificate =>
      'The server\'s security certificate was refused. Check the address, or ask the server\'s owner to fix the certificate.';

  @override
  String get errMixedContent =>
      'A page opened over https cannot talk to an http server. Use the server\'s https address.';

  @override
  String get errUnauthenticated => 'The server does not accept this token.';

  @override
  String get errTokenInvalid =>
      'That token is not valid. It may be mistyped, revoked or expired.';

  @override
  String get errPairInvalid =>
      'That pairing code is not valid. It may be mistyped, already used, or older than ten minutes. Ask for a new one.';

  @override
  String get errForbidden => 'Your token\'s role does not allow this.';

  @override
  String get errNotFound => 'That does not exist, or you cannot see it.';

  @override
  String get errConflict =>
      'That conflicts with the current state, for example a job is already running.';

  @override
  String get errStale =>
      'This changed since you opened it. Reload to see the latest version.';

  @override
  String get errGone => 'That is gone, for example an export that expired.';

  @override
  String get errInvalid => 'Some of what you entered is not valid.';

  @override
  String errRateLimited(int seconds) {
    return 'Too many requests. Try again in $seconds seconds.';
  }

  @override
  String get errRateLimitedNoWait =>
      'Too many requests. Wait a moment and try again.';

  @override
  String get errServer => 'The server had a problem. Try again in a moment.';

  @override
  String get errUnknown => 'Something went wrong.';

  @override
  String homeSignedInAs(String name, String role) {
    return 'Signed in as $name ($role)';
  }

  @override
  String get roleViewer => 'viewer';

  @override
  String get roleEditor => 'editor';

  @override
  String get roleOwner => 'owner';

  @override
  String get reload => 'Reload';

  @override
  String get emptyDefault => 'Nothing here yet.';

  @override
  String get loadingLabel => 'Loading';

  @override
  String get navNovels => 'Novels';

  @override
  String get navSettings => 'Settings';

  @override
  String get searchPlaceholder => 'Search or run a command…';

  @override
  String get commandPaletteTitle => 'Command palette';

  @override
  String get commandNoResults => 'No matching command.';

  @override
  String get commandGoNovels => 'Go to novels';

  @override
  String get commandGoSettings => 'Open settings';

  @override
  String get commandThemeSystem => 'Use the system theme';

  @override
  String get commandThemeLight => 'Use the light theme';

  @override
  String get commandThemeDark => 'Use the dark theme';

  @override
  String get commandSwitchServer => 'Switch server';

  @override
  String get novelsPlaceholder => 'Your novels will be listed here.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeTitle => 'Theme';

  @override
  String get modeSystem => 'System';

  @override
  String get modeLight => 'Light';

  @override
  String get modeDark => 'Dark';

  @override
  String get accentTitle => 'Accent colour';

  @override
  String get accentSystem => 'System';

  @override
  String get accentMonochrome => 'Black and white';

  @override
  String get accentCustom => 'Custom';

  @override
  String get accentHexLabel => 'Colour (hex, like 7C3AED)';

  @override
  String get accentHexInvalid => 'Enter six hex digits, like 7C3AED.';

  @override
  String get accentAdjusted =>
      'Adjusted slightly so text on it stays readable.';

  @override
  String get accentNoSystem =>
      'This device gives no system colour, so black and white is used.';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentGray => 'Gray';

  @override
  String get accentGreen => 'Green';

  @override
  String get accentNeutral => 'Neutral';

  @override
  String get accentOrange => 'Orange';

  @override
  String get accentRed => 'Red';

  @override
  String get accentRose => 'Rose';

  @override
  String get accentSlate => 'Slate';

  @override
  String get accentStone => 'Stone';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentYellow => 'Yellow';

  @override
  String get accentZinc => 'Zinc';

  @override
  String get densityTitle => 'Density';

  @override
  String get densityComfortable => 'Comfortable';

  @override
  String get densityCompact => 'Compact';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageBangla => 'বাংলা';

  @override
  String get serversTitle => 'Servers';

  @override
  String get serverInUse => 'In use';

  @override
  String get aboutTitle => 'About';

  @override
  String appVersionLine(String version) {
    return 'App version $version';
  }

  @override
  String serverVersionLine(String version) {
    return 'Server version $version';
  }

  @override
  String get novelsTitle => 'Novels';

  @override
  String get newNovel => 'New novel';

  @override
  String get novelsEmpty => 'You have no novels yet. Create one to begin.';

  @override
  String get novelsEmptyViewer => 'No novel has been shared with you yet.';

  @override
  String get novelTitleLabel => 'Title';

  @override
  String get novelLanguageLabel => 'Language of the novel';

  @override
  String get novelLanguageNote => 'Set once, when the novel is created.';

  @override
  String get novelPremiseLabel => 'Premise';

  @override
  String get novelPremiseHint =>
      'What the novel is about, in a few paragraphs.';

  @override
  String get novelStyleLabel => 'Style guide';

  @override
  String get novelStyleHint =>
      'Voice, point of view, tense, tone, words to avoid.';

  @override
  String get novelLanguageEn => 'English';

  @override
  String get novelLanguageBn => 'Bangla';

  @override
  String get createNovel => 'Create novel';

  @override
  String get creating => 'Creating…';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get saving => 'Saving…';

  @override
  String get saved => 'Saved.';

  @override
  String get cancel => 'Cancel';

  @override
  String get fieldRequired => 'This is required.';

  @override
  String fieldTooLong(int max, int count) {
    return 'At most $max characters ($count entered).';
  }

  @override
  String charCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String get tabOverview => 'Overview';

  @override
  String get tabBrief => 'Brief';

  @override
  String get backToNovels => 'All novels';

  @override
  String get statChapters => 'Chapters';

  @override
  String get statScenes => 'Scenes';

  @override
  String get statWritten => 'Scenes written';

  @override
  String get statWords => 'Words';

  @override
  String get statStale => 'Scenes to review';

  @override
  String get statSpent => 'Spent';

  @override
  String get statBudget => 'Budget left';

  @override
  String get statNoBudget => 'No cap';

  @override
  String progressLabel(int written, int total) {
    return '$written of $total scenes written';
  }

  @override
  String runningJob(String kind) {
    return 'A job is running: $kind';
  }

  @override
  String jobPaused(String status) {
    return 'A job is paused: $status';
  }

  @override
  String get noJobs => 'No job is running.';

  @override
  String get deleteNovel => 'Delete novel';

  @override
  String deleteTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get deleteBody =>
      'This deletes the novel with its chapters, every revision of its prose, its canon, jobs and exports. It cannot be undone.';

  @override
  String get deleteTypeToConfirm => 'Type the title to confirm.';

  @override
  String get deleteConfirmButton => 'Delete forever';

  @override
  String get deleting => 'Deleting…';

  @override
  String get errJobRunning =>
      'A job is working on this novel. Wait for it to finish or cancel it first.';

  @override
  String get readOnlyNovel => 'You can read this novel but not change it.';

  @override
  String get changedElsewhere =>
      'Someone changed this novel while you were editing. Reload to see their version; your text is still in the form.';

  @override
  String get loadMore => 'Load more';

  @override
  String get tabOutline => 'Outline';

  @override
  String get outlineNoReorder =>
      'Chapters and scenes are added at the end. Reordering is not available yet.';

  @override
  String get addChapter => 'Add chapter';

  @override
  String get addScene => 'Add scene';

  @override
  String get addSceneNote => 'Scenes can only be added to the last chapter.';

  @override
  String chapterLabel(int number) {
    return 'Chapter $number';
  }

  @override
  String get chapterTitleLabel => 'Chapter title';

  @override
  String get chapterOutlineLabel => 'What happens in this chapter';

  @override
  String get editChapter => 'Edit chapter';

  @override
  String get newChapter => 'New chapter';

  @override
  String get untitledChapter => 'Untitled';

  @override
  String sceneLabel(int number) {
    return 'Scene $number';
  }

  @override
  String get sceneBriefLabel => 'What happens in this scene';

  @override
  String get editScene => 'Edit scene';

  @override
  String get newScene => 'New scene';

  @override
  String get sceneWritten => 'Written';

  @override
  String get sceneNotWritten => 'Not written';

  @override
  String get sceneStale => 'Needs review';

  @override
  String get summaryStale => 'Summary out of date';

  @override
  String get outlineEmpty => 'This novel has no chapters yet.';

  @override
  String get outlineBusy =>
      'A job is working on this novel, so chapters and scenes cannot be added right now.';

  @override
  String get expand => 'Show scenes';

  @override
  String get collapse => 'Hide scenes';

  @override
  String scenesCount(int count) {
    return '$count scenes';
  }

  @override
  String get read => 'Read';

  @override
  String get tabRead => 'Read';

  @override
  String get readEmpty => 'Nothing has been written yet.';

  @override
  String get readSceneNotWritten => 'This scene has not been written yet.';

  @override
  String get readFontSize => 'Text size';

  @override
  String get readWidth => 'Line width';

  @override
  String get readNarrow => 'Narrow';

  @override
  String get readMedium => 'Medium';

  @override
  String get readWide => 'Wide';

  @override
  String get readLoadError => 'This scene could not be loaded.';

  @override
  String words(int count) {
    return '$count words';
  }

  @override
  String get tabWrite => 'Write';

  @override
  String get writePickScene => 'Choose a scene to write';

  @override
  String get writeNoScenes => 'Add a chapter and a scene in the outline first.';

  @override
  String writeBrief(String brief) {
    return 'Brief: $brief';
  }

  @override
  String get writeBriefEmpty => 'This scene has no brief.';

  @override
  String get writeNotWrittenYet =>
      'Nothing is written for this scene yet. What you save becomes its first revision.';

  @override
  String get writeSave => 'Save revision';

  @override
  String get writeSaving => 'Saving…';

  @override
  String writeSavedAs(int words) {
    return 'Saved as a new revision ($words words).';
  }

  @override
  String get writeUnsaved => 'Unsaved changes';

  @override
  String get writeNoChanges => 'No changes to save.';

  @override
  String get writeEmpty => 'The text cannot be empty.';

  @override
  String writeTooLong(int count, int max) {
    return 'The text is too long: $count of at most $max characters.';
  }

  @override
  String get writeDraftKept =>
      'You have unsaved changes from earlier on this scene.';

  @override
  String get writeDraftRestore => 'Restore them';

  @override
  String get writeDraftDiscard => 'Discard them';

  @override
  String get writeReadOnly => 'You can read this scene but not change it.';

  @override
  String writeWordsChars(int words, int chars) {
    return '$words words · $chars characters';
  }

  @override
  String get conflictTitle => 'Someone changed this scene';

  @override
  String get conflictBody =>
      'The scene was saved by someone else (or by a job) while you were writing. Below is what changed between their version and yours.';

  @override
  String get conflictKeepMine => 'Keep mine';

  @override
  String get conflictKeepMineNote =>
      'Saves yours on top of theirs. Theirs stays in the history.';

  @override
  String get conflictTakeTheirs => 'Take theirs';

  @override
  String get conflictTakeTheirsNote => 'Discards what you typed.';

  @override
  String get conflictKeepEditing => 'Keep editing';

  @override
  String get conflictLoading => 'Loading their version…';

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmpty => 'No revisions yet.';

  @override
  String get historyCurrent => 'Current';

  @override
  String historyStep(int step) {
    return 'Step $step';
  }

  @override
  String get authorModel => 'Model';

  @override
  String get authorHuman => 'Person';

  @override
  String get historyShowChanges => 'Show changes';

  @override
  String get historyHideChanges => 'Hide changes';

  @override
  String get historyRestore => 'Restore this version';

  @override
  String get historyRestored => 'Restored as a new revision.';

  @override
  String get historyFirst => 'First revision';

  @override
  String get historyNoChange => 'Same as the version before it.';

  @override
  String get diffAdded => 'Added';

  @override
  String get diffRemoved => 'Removed';

  @override
  String diffSummary(int added, int removed) {
    return '$added words added, $removed words removed';
  }

  @override
  String get reviseButton => 'Update canon from my edit';

  @override
  String get reviseTitle => 'Update canon from this scene?';

  @override
  String get reviseBody =>
      'Starts a job that reads the scene as it is now and brings the story\'s facts in line with it. It uses the language model, so it costs money.';

  @override
  String get reviseBudgetLabel => 'Spending limit for this job (USD, optional)';

  @override
  String get reviseStart => 'Start the job';

  @override
  String get reviseStarting => 'Starting…';

  @override
  String get reviseStarted =>
      'The job was started. Its progress will appear under Jobs.';

  @override
  String get reviseNeedsSave =>
      'Save your changes first: the job reads the saved scene.';

  @override
  String get moneyInvalid =>
      'Enter an amount like 1.50 (up to 9999.999999, at most six decimals).';

  @override
  String get close => 'Close';

  @override
  String get tabJobs => 'Jobs';

  @override
  String jobTitle(String kind) {
    return '$kind job';
  }

  @override
  String get kindSetup => 'Setup';

  @override
  String get kindGenerate => 'Writing';

  @override
  String get kindExport => 'Export';

  @override
  String get kindRepair => 'Repair';

  @override
  String get kindRevise => 'Re-read';

  @override
  String get statusQueued => 'Waiting to start';

  @override
  String get statusRunning => 'Running';

  @override
  String get statusWaiting => 'Waiting for your approval';

  @override
  String get statusPaused => 'Paused: spending limit';

  @override
  String get statusSucceeded => 'Finished';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get gateBibleName => 'the story bible';

  @override
  String get gateOutlineName => 'the outline';

  @override
  String get gateSceneName => 'the next scene';

  @override
  String get gateChapterName => 'the chapter';

  @override
  String gateTitle(String gate) {
    return 'Approve $gate?';
  }

  @override
  String get gateBibleBody =>
      'The story bible is written: the characters, places and facts the novel will follow. Approve it to continue with the outline.';

  @override
  String get gateOutlineBody =>
      'The chapter outline is written. Read it, change what you like, then approve it.';

  @override
  String get gateSceneBody =>
      'The job is waiting before or after a scene. Read or write it, then approve to continue.';

  @override
  String get gateChapterBody =>
      'A chapter is finished. Read it, then approve to continue.';

  @override
  String get gateUnknownBody =>
      'The job is waiting for approval, but this server does not say which. Use the command line to approve it.';

  @override
  String get gateReview => 'Review it';

  @override
  String get gateApprove => 'Approve and continue';

  @override
  String get gateDecline => 'Decline';

  @override
  String get gateSent => 'Your answer was sent. Waiting for the worker.';

  @override
  String get declineTitle => 'Decline and stop the job?';

  @override
  String get declineBody =>
      'The job ends as cancelled. Work already written stays.';

  @override
  String get jobCancel => 'Cancel job';

  @override
  String get jobCancelTitle => 'Cancel this job?';

  @override
  String get jobCancelBody =>
      'The job stops before its next step. Work already written stays, and what was spent is spent.';

  @override
  String get jobCancelConfirm => 'Yes, cancel it';

  @override
  String get jobKeep => 'Keep it running';

  @override
  String get jobResume => 'Resume job';

  @override
  String jobStopped(String code) {
    return 'This job stopped with the error code $code.';
  }

  @override
  String get budgetPausedTitle => 'The spending limit was reached';

  @override
  String budgetPausedBody(String spent) {
    return 'This job has spent $spent. Raise its limit to continue, or cancel it. If the limit reached is the novel\'s, raise that one in the novel\'s settings.';
  }

  @override
  String get budgetNewLimit => 'New limit for this job (USD)';

  @override
  String get budgetRaise => 'Raise the limit and continue';

  @override
  String get liveConnecting => 'Connecting…';

  @override
  String get liveNow => 'Live';

  @override
  String get liveReconnecting => 'Reconnecting…';

  @override
  String get livePolling => 'Checking every few seconds';

  @override
  String get liveEnded => 'Finished following';

  @override
  String get liveRefused =>
      'The live updates were refused. Reload to try again.';

  @override
  String get jobProgress => 'Progress';

  @override
  String get jobNoEvents => 'Nothing has happened yet.';

  @override
  String eventStatus(String status) {
    return 'Now: $status';
  }

  @override
  String eventBible(int characters, int facts) {
    return 'Story bible written: $characters characters, $facts facts';
  }

  @override
  String eventOutline(int chapters, int scenes) {
    return 'Outline written: $chapters chapters, $scenes scenes';
  }

  @override
  String eventSceneCommitted(int number, int words) {
    return 'Scene $number written: $words words';
  }

  @override
  String eventSceneEdited(int number, int words) {
    return 'Scene $number revised by the editor: $words words';
  }

  @override
  String eventSceneNotes(int repairs, int unresolved) {
    return '$repairs repairs, $unresolved unresolved';
  }

  @override
  String eventSceneRevised(int number, int added, int retracted, int stale) {
    return 'Scene $number re-read: $added facts added, $retracted retracted, $stale later scenes to review';
  }

  @override
  String eventRepair(int number) {
    return 'A repair is proposed for scene $number';
  }

  @override
  String eventExport(String format) {
    return 'The $format export is ready';
  }

  @override
  String get eventPaused => 'Paused: the spending limit was reached';

  @override
  String get jobNone => 'No jobs have run for this novel yet.';

  @override
  String get jobOpen => 'Open job';

  @override
  String jobSpent(String spent) {
    return 'Spent on this job: $spent';
  }

  @override
  String get setupButton => 'Set up this novel';

  @override
  String get setupTitle => 'Set up the novel';

  @override
  String get setupBody =>
      'A job writes the story bible (characters, places, rules) and then an outline of chapters and scenes from your brief. It uses the language model, so it costs money.';

  @override
  String get setupBriefLabel => 'What the novel is about';

  @override
  String get setupChapters => 'Chapters';

  @override
  String get setupScenes => 'Scenes per chapter';

  @override
  String get setupGateBible => 'Pause for my approval after the story bible';

  @override
  String get setupGateOutline => 'Pause for my approval after the outline';

  @override
  String get jobBudgetLabel => 'Spending limit for this job (USD, optional)';

  @override
  String get setupStart => 'Start setup';

  @override
  String get setupStarting => 'Starting…';

  @override
  String get setupViewerOnly => 'Your role can watch jobs but not start them.';

  @override
  String numberRange(int min, int max) {
    return 'Enter a number from $min to $max.';
  }

  @override
  String get noModels =>
      'The server has no model configured, so a job would fail. The server\'s owner must configure one first.';

  @override
  String get noWorker =>
      'No worker is running. The job will wait until one starts.';

  @override
  String get errJobNotStarted =>
      'The job has not started yet, so there is nothing to answer.';

  @override
  String get errJobCannotResume => 'This job cannot be resumed.';

  @override
  String get errJobState =>
      'The job has moved on, so this can no longer be done.';

  @override
  String get errStillStarting =>
      'The first request is still being handled. Try again in a moment.';

  @override
  String get errKeyReused =>
      'That was already sent with different details. Try again.';

  @override
  String get errTierUnconfigured =>
      'This novel asks for a model tier the server has not configured. Change it in the novel\'s model settings.';

  @override
  String get errBudgetExceeded => 'The spending limit does not allow this.';

  @override
  String get jobErrOutput =>
      'A model kept answering in a form that could not be used.';

  @override
  String get jobErrRequest =>
      'A request to the model failed and no fallback could answer.';

  @override
  String get jobErrUnpriced =>
      'A model has no known price, so its spending could not be limited.';

  @override
  String get jobErrDraft =>
      'The draft was rejected on every attempt, so nothing was saved.';

  @override
  String get jobErrTier =>
      'The novel asks for a model tier the server does not have.';

  @override
  String get jobErrEmbedding =>
      'The model used to recall earlier passages failed.';

  @override
  String get jobErrContext =>
      'The facts this scene needs do not fit what the model can read at once.';

  @override
  String get jobErrInternal => 'An unexpected failure.';

  @override
  String get generateTitle => 'Write scenes';

  @override
  String get generateBody =>
      'A job writes the prose of the outlined scenes, checking each against the story\'s facts. It uses the language model, so it costs money.';

  @override
  String get generateNoChapters =>
      'There is nothing to write yet: the novel has no chapters.';

  @override
  String get generateAllChapters => 'Write all chapters';

  @override
  String generateChapterRow(int number, int written, int scenes) {
    return 'Chapter $number: $written of $scenes scenes written';
  }

  @override
  String get generatePickOne => 'Choose at least one chapter.';

  @override
  String get generateMode => 'How much should it check in with you?';

  @override
  String get modeAutonomous => 'On its own';

  @override
  String get modeAutonomousHint => 'Writes everything without stopping.';

  @override
  String get modeGated => 'Pause for approval';

  @override
  String get modeGatedHint =>
      'Stops after each scene or chapter until you approve.';

  @override
  String get modeCowrite => 'Write together';

  @override
  String get modeCowriteHint =>
      'Stops before each unwritten scene, so you can direct it or write it yourself. What you write is read, not replaced.';

  @override
  String get gateAfterScene => 'Pause after each scene';

  @override
  String get gateAfterChapter => 'Pause after each chapter';

  @override
  String get generatePickGate => 'Choose when to pause.';

  @override
  String get generateForceEditor =>
      'Run the editor pass on every scene, even good ones';

  @override
  String get generateStart => 'Start writing';

  @override
  String get generateButton => 'Write scenes';

  @override
  String get gateWrite => 'Write or edit';

  @override
  String get tabSpend => 'Spend and models';

  @override
  String get spendTitle => 'What this novel has spent';

  @override
  String get spendTotal => 'Counted against the cap';

  @override
  String get spendCap => 'Cap';

  @override
  String get spendRemaining => 'Remaining';

  @override
  String get spendSettled => 'Billed';

  @override
  String get spendInFlight => 'Reserved by a running job';

  @override
  String get spendUnresolved => 'Possibly billed, never confirmed';

  @override
  String get spendPerThousand => 'Per 1,000 words';

  @override
  String get spendByRole => 'By role';

  @override
  String get spendNone => 'Nothing has been spent yet.';

  @override
  String spendRoleLine(int calls, String input, String output) {
    String _temp0 = intl.Intl.pluralLogic(
      calls,
      locale: localeName,
      other: '$calls calls',
      one: '1 call',
    );
    return '$_temp0, $input tokens in, $output tokens out';
  }

  @override
  String get novelSettingsTitle => 'Spending cap and models';

  @override
  String get settingsOwnerOnly =>
      'Only an owner of this novel can change these.';

  @override
  String get capLabel =>
      'Cap on all spending for this novel (USD, empty for none)';

  @override
  String get capInvalid =>
      'Enter an amount like 5 or 12.50 (up to 999999.999999).';

  @override
  String capBelowSpent(String spent) {
    return '$spent is already counted, so this cap stops all new work.';
  }

  @override
  String get tiersTitle => 'Which models each role uses';

  @override
  String tierDefault(String tier) {
    return 'Default ($tier)';
  }

  @override
  String get tierPremium => 'Premium';

  @override
  String get tierStandard => 'Standard';

  @override
  String get tierEconomy => 'Economy';

  @override
  String get tierLocal => 'Local';

  @override
  String tierMissing(String tier) {
    return '$tier (not configured)';
  }

  @override
  String tiersUnconfigured(String roles) {
    return 'These roles would use a tier the server has not configured, so jobs would fail: $roles.';
  }

  @override
  String tierModels(String tier, String models) {
    return '$tier: $models';
  }

  @override
  String get roleArchitect => 'Story architect';

  @override
  String get roleOutliner => 'Outliner';

  @override
  String get rolePlanner => 'Scene planner';

  @override
  String get roleNovelist => 'Novelist';

  @override
  String get roleExtractor => 'Fact extractor';

  @override
  String get roleValidator => 'Validator';

  @override
  String get roleImpact => 'Impact checker';

  @override
  String get roleSummarizer => 'Summarizer';

  @override
  String get roleLineEditor => 'Line editor';

  @override
  String get spendOpen => 'Open spending';

  @override
  String get editorsOnly => 'Spending is shown to editors and owners.';

  @override
  String get jobsHistory => 'All jobs';

  @override
  String get jobsHistoryHide => 'Back to the job';

  @override
  String jobsStartedAt(String when) {
    return 'Started $when';
  }

  @override
  String get tabBible => 'Bible';

  @override
  String get bibleCharacters => 'Characters';

  @override
  String get biblePlaces => 'Places';

  @override
  String get bibleItems => 'Items';

  @override
  String get bibleGroups => 'Groups';

  @override
  String get bibleRules => 'World rules';

  @override
  String get bibleArcs => 'Story arcs';

  @override
  String get bibleAdd => 'Add';

  @override
  String get bibleEmpty => 'Nothing here yet.';

  @override
  String get bibleNew => 'New entry';

  @override
  String get bibleEdit => 'Edit';

  @override
  String get bibleDelete => 'Delete';

  @override
  String get bibleKindLabel => 'Kind';

  @override
  String get kindCharacter => 'Character';

  @override
  String get kindLocation => 'Place';

  @override
  String get kindItem => 'Item';

  @override
  String get kindGroup => 'Group';

  @override
  String get bibleNameLabel => 'Name';

  @override
  String get bibleAliasesLabel => 'Other names, one per line';

  @override
  String bibleAliasesTooMany(int max) {
    return 'At most $max other names.';
  }

  @override
  String get bibleDescriptionLabel => 'Description';

  @override
  String bibleAliases(String names) {
    return 'Also: $names';
  }

  @override
  String bibleDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get bibleDeleteBody =>
      'This removes the entry from the story bible. It cannot be undone.';

  @override
  String get errEntityInUse =>
      'The story\'s facts still refer to this, so it cannot be deleted.';

  @override
  String get bibleLoadTheirs => 'Load their version';

  @override
  String get bibleStale => 'Someone changed this entry while you were editing.';

  @override
  String get rulesHint =>
      'Facts about the world that every scene must respect.';

  @override
  String get arcsHint => 'The through-lines of the story.';

  @override
  String get listAddLine => 'Add a line';

  @override
  String get listRemoveLine => 'Remove';

  @override
  String get listEmptyLine => 'Write something or remove the line.';

  @override
  String listFull(int max) {
    return 'At most $max lines.';
  }

  @override
  String get bibleThreads => 'Plot threads';

  @override
  String get bibleForeshadowing => 'Foreshadowing';

  @override
  String get threadsHint =>
      'Questions and lines of action the story has opened and must close.';

  @override
  String get foreshadowHint =>
      'Things planted early that the story must pay off.';

  @override
  String get storyOpen => 'Open';

  @override
  String get storyResolved => 'Resolved';

  @override
  String get storyAll => 'All';

  @override
  String get storyNewThread => 'New plot thread';

  @override
  String get storyNewForeshadow => 'New foreshadowing';

  @override
  String get storyTextLabel => 'What it is';

  @override
  String get storyOpensLabel => 'Opened in scene (empty: from the start)';

  @override
  String get storyFromStart => 'From the start';

  @override
  String storyOpenedIn(int scene) {
    return 'Opened in scene $scene';
  }

  @override
  String storyResolvedIn(int scene) {
    return 'Resolved in scene $scene';
  }

  @override
  String get storyResolve => 'Resolve';

  @override
  String get storyResolveTitle => 'Which scene resolves it?';

  @override
  String get storyResolveLabel => 'Scene number';

  @override
  String storySceneNumber(int min) {
    return 'Enter a scene number of $min or more.';
  }

  @override
  String get storyDeleteTitle => 'Delete this entry?';

  @override
  String get storyDeleteBody =>
      'Use this for a mistake. To say the story has dealt with it, resolve it instead.';

  @override
  String get tabCanon => 'Canon';

  @override
  String get canonHint =>
      'Everything the story has established: what was read from the prose and what you stated.';

  @override
  String get canonSearchLabel => 'Words in the fact';

  @override
  String get canonSearch => 'Search';

  @override
  String get canonAbout => 'About';

  @override
  String get canonAny => 'Any';

  @override
  String get canonKind => 'Kind';

  @override
  String get canonStatus => 'Status';

  @override
  String get canonOrigin => 'Source';

  @override
  String get canonAsOf => 'Holds at scene';

  @override
  String get kindFact => 'Fact';

  @override
  String get kindBelief => 'Belief';

  @override
  String get kindPlan => 'Plan';

  @override
  String get kindRule => 'Rule';

  @override
  String get kindForeshadow => 'Foreshadowing';

  @override
  String get statusActive => 'Active';

  @override
  String get statusStale => 'Needs checking';

  @override
  String get statusRetracted => 'Retracted';

  @override
  String get originExtracted => 'Read from the prose';

  @override
  String get originAuthor => 'Stated by the author';

  @override
  String get canonFrom => 'From the start';

  @override
  String canonFromScene(int from) {
    return 'From scene $from';
  }

  @override
  String canonUntil(int to) {
    return 'until scene $to';
  }

  @override
  String canonKnownTo(String names) {
    return 'Known to: $names';
  }

  @override
  String get canonDetails => 'Details';

  @override
  String get canonEvidence => 'Read from';

  @override
  String get canonNoEvidence => 'No prose is cited for this fact.';

  @override
  String canonEvidenceScene(int scene) {
    return 'Scene $scene';
  }

  @override
  String get canonEvidenceGone => 'The cited text is not available.';

  @override
  String get canonState => 'State a fact';

  @override
  String get canonPredicate => 'What is said (like located_at)';

  @override
  String get canonPredicateInvalid =>
      'Use lower-case English letters, digits and _, starting with a letter.';

  @override
  String get canonObjectEntity => 'Points to an entry';

  @override
  String get canonObjectValue => 'A value';

  @override
  String get canonValueLabel => 'Value';

  @override
  String get canonEntryLabel => 'Entry';

  @override
  String get canonFromLabel => 'Holds from scene (empty: the start)';

  @override
  String get canonUntilLabel => 'Holds until scene (empty: still holds)';

  @override
  String get canonKnownLabel => 'Who knows it';

  @override
  String get canonEveryone => 'Everyone';

  @override
  String get canonChoose => 'Choose one';

  @override
  String get canonNoEntities =>
      'Add characters or places to the story bible first.';

  @override
  String get canonClose => 'Stops holding…';

  @override
  String get canonCloseTitle => 'From which scene does it no longer hold?';

  @override
  String get canonRetract => 'Retract';

  @override
  String get canonRetractTitle => 'Retract this fact?';

  @override
  String get canonRetractBody =>
      'It will no longer be relied on. Use this for a fact that was never true.';

  @override
  String get errCanonUnknownEntity => 'An entry named here no longer exists.';

  @override
  String get errCanonClose =>
      'This fact cannot be changed that way; it may already be closed or retracted.';

  @override
  String get tabReview => 'Review';

  @override
  String get impactTitle => 'Scenes an edit may have left behind';

  @override
  String get impactHint =>
      'When you change a scene, later scenes that relied on the old facts are listed here.';

  @override
  String get impactNone => 'Nothing needs review.';

  @override
  String impactChanged(String name, String predicate) {
    return '$name: “$predicate” changed';
  }

  @override
  String impactMentions(String name) {
    return 'Mentions $name, who changed';
  }

  @override
  String get impactDeletedEntry => 'a removed entry';

  @override
  String impactCause(int scene) {
    return 'Caused by the edit of scene $scene';
  }

  @override
  String get impactFine => 'It is fine as it is';

  @override
  String get impactOpen => 'Open the scene';

  @override
  String repairPropose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Propose repairs for $count scenes',
      one: 'Propose a repair for 1 scene',
    );
    return '$_temp0';
  }

  @override
  String get repairProposeHint =>
      'A job writes a proposed new version of each chosen scene. Nothing changes until you approve it.';

  @override
  String get repairsTitle => 'Proposed repairs';

  @override
  String get repairsNone => 'No proposed repairs.';

  @override
  String get repairsShowAll => 'Show decided ones too';

  @override
  String repairScene(int scene) {
    return 'Scene $scene';
  }

  @override
  String repairUnresolved(int count) {
    return '$count problems still seen';
  }

  @override
  String get repairClean => 'No problems seen';

  @override
  String get repairProposed => 'Proposed';

  @override
  String get repairApproved => 'Approved';

  @override
  String get repairRejected => 'Rejected';

  @override
  String get repairSuperseded => 'Replaced';

  @override
  String get repairReview => 'Review';

  @override
  String get repairApprove => 'Publish this version';

  @override
  String get repairReject => 'Reject';

  @override
  String get repairFullText => 'Show the whole proposed text';

  @override
  String get repairChanges => 'Show the changes';

  @override
  String get errRepairNotProposed => 'This repair was already decided.';

  @override
  String get errRepairStale =>
      'The scene changed after this repair was written, so it cannot be published.';

  @override
  String get tabBranches => 'Branches';

  @override
  String get branchesHint =>
      'A branch is another version of the story from a chosen point. The main line stays as it is.';

  @override
  String get branchMain => 'main line';

  @override
  String branchFrom(String parent) {
    return 'Forked from $parent';
  }

  @override
  String branchShares(int scene) {
    return 'Shares the scenes up to $scene';
  }

  @override
  String get branchSharesAll => 'Started with all the scenes';

  @override
  String branchScenes(int count) {
    return '$count scenes with prose';
  }

  @override
  String get branchCurrent => 'Working here';

  @override
  String get branchSwitch => 'Work on this';

  @override
  String get branchFork => 'New branch';

  @override
  String get branchNameLabel => 'Name (letters, digits, . _ -)';

  @override
  String get branchNameInvalid =>
      'Start with a letter or digit; use letters, digits, . _ - (up to 64).';

  @override
  String get branchFromLabel => 'Fork from';

  @override
  String get branchAtLabel => 'Keep scenes up to number (empty: all; 0: none)';

  @override
  String get errBranchName => 'A branch with this name already exists.';

  @override
  String branchOn(String name) {
    return 'You are working on the branch “$name”.';
  }

  @override
  String get branchBack => 'Back to the main line';

  @override
  String get compareTitle => 'Compare a scene across branches';

  @override
  String get compareScene => 'Scene number';

  @override
  String get compareLeft => 'From';

  @override
  String get compareRight => 'To';

  @override
  String get compareRun => 'Compare';

  @override
  String get compareNoScene => 'There is no scene with that number.';

  @override
  String get compareSame => 'Both say the same.';

  @override
  String get tabExports => 'Exports';

  @override
  String get exportsHint =>
      'The whole manuscript as one file. Exports expire after a while; make a new one when one does.';

  @override
  String get exportMake => 'Make an export';

  @override
  String get exportFormat => 'Format';

  @override
  String get exportsNone => 'No exports yet.';

  @override
  String get exportDownload => 'Download';

  @override
  String get exportDownloading => 'Downloading…';

  @override
  String exportSaved(String name) {
    return 'Saved $name.';
  }

  @override
  String get exportExpired => 'Expired';

  @override
  String exportExpires(String when) {
    return 'Expires $when';
  }

  @override
  String exportDetails(String words, String size) {
    return '$words words · $size';
  }

  @override
  String get exportSaveFailed => 'The file could not be saved.';

  @override
  String get exportsGo => 'Go to exports';

  @override
  String get tokenNotSaved =>
      'Your token could not be saved on this device, so you will need to sign in again next time.';

  @override
  String get adminProviders => 'Providers';

  @override
  String get providersHint =>
      'A provider connection is where models are called and the key that signs in. Models are set up on the Models page and refer to a connection.';

  @override
  String get secretStoreOff =>
      'This server has no secret key set (NOVELIST_SECRET_KEY), so it cannot keep provider keys. Set it and restart the server.';

  @override
  String secretStoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count stored keys cannot be read: the server\'s secret key changed. Enter them again.',
      one: '1 stored key cannot be read: the server\'s secret key changed. Enter it again.',
    );
    return '$_temp0';
  }

  @override
  String get providerNew => 'New provider';

  @override
  String get providerEdit => 'Edit';

  @override
  String get providerSave => 'Save';

  @override
  String get providerName => 'Name';

  @override
  String get providerKind => 'Kind';

  @override
  String get providerUrl => 'Address';

  @override
  String get providerUrlHint => 'https://… (http only for this computer)';

  @override
  String get providerUrlInvalid =>
      'Use an https:// address; http works only for localhost.';

  @override
  String get providerUrlNeeded => 'This kind of connection needs an address.';

  @override
  String get providerKey => 'API key';

  @override
  String get providerKeyHint =>
      'Kept sealed on the server. It is never shown again.';

  @override
  String get providerKeyStored => 'A key is stored';

  @override
  String get providerKeyNone => 'No key';

  @override
  String get providerKeyUnreadable => 'The stored key cannot be read';

  @override
  String get providerSetKey => 'Set key';

  @override
  String get providerReplaceKey => 'Replace key';

  @override
  String get providerClearKey => 'Remove key';

  @override
  String get providerDelete => 'Delete';

  @override
  String providerDeleteConfirm(String name) {
    return 'Delete “$name”? Its stored key is removed too.';
  }

  @override
  String get providersNone => 'No providers yet.';

  @override
  String get kindAnthropic => 'Anthropic';

  @override
  String get kindGemini => 'Google Gemini';

  @override
  String get kindOpenai => 'OpenAI-compatible';

  @override
  String get kindOllama => 'Ollama (this network)';

  @override
  String get errProviderInUse =>
      'The saved model configuration still uses this connection. Change the configuration first.';

  @override
  String get errProviderName => 'A provider with this name exists.';

  @override
  String get errSecretStore =>
      'This server has no secret key, so a key cannot be stored.';

  @override
  String get navAdmin => 'Admin';

  @override
  String get adminAccess => 'Access';

  @override
  String get adminOwnerOnly => 'Administration needs an owner token.';

  @override
  String get accessHint =>
      'Tokens decide who can use this server and which novels they reach. A token\'s secret is shown once, when it is made.';

  @override
  String get tokenNew => 'New token';

  @override
  String get tokenPair => 'Pair a device';

  @override
  String get tokenName => 'Name';

  @override
  String get tokenNameHint => 'What it is for, for example “phone”';

  @override
  String get tokenRole => 'Role';

  @override
  String get tokenExpiry => 'Stops working after this many days (empty: never)';

  @override
  String get tokenExpiryInvalid => 'A whole number of days from 1 to 3650.';

  @override
  String get tokenNameRequired => 'Give it a name.';

  @override
  String get tokenAdultOption => 'May see and write explicit novels';

  @override
  String get tokenRevoked => 'Revoked';

  @override
  String get tokenThis => 'This device';

  @override
  String tokenExpires(String when) {
    return 'Expires $when';
  }

  @override
  String get tokenNoExpiry => 'Does not expire';

  @override
  String tokenReaches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reaches $count novels',
      one: 'Reaches 1 novel',
      zero: 'Reaches no novel',
    );
    return '$_temp0';
  }

  @override
  String get tokenReachesAll => 'Reaches every novel';

  @override
  String get tokenRevoke => 'Revoke';

  @override
  String tokenRevokeConfirm(String name) {
    return 'Revoke “$name”? It stops working at once and cannot be turned back on.';
  }

  @override
  String get tokenSecretTitle => 'Copy the token now';

  @override
  String get tokenSecretHint =>
      'This is the only time it is shown. Keep it somewhere safe: anyone who has it has this access.';

  @override
  String get tokenCopy => 'Copy';

  @override
  String get tokenCopied => 'Copied';

  @override
  String get pairTitle => 'Pair a device';

  @override
  String get pairHint =>
      'A code that works once, within ten minutes. On the other device, sign in with a pairing code.';

  @override
  String get pairCode => 'Pairing code';

  @override
  String get pairQr => 'The link for a QR code: the server and the code';

  @override
  String pairExpires(String when) {
    return 'Works once, until $when.';
  }

  @override
  String get grantsTitle => 'Access to novels';

  @override
  String get grantsOpen => 'Novels';

  @override
  String get grantsNone => 'None: this token reaches no novel.';

  @override
  String get grantsAll => 'An owner token reaches every novel.';

  @override
  String get grantAdd => 'Add';

  @override
  String get grantRemove => 'Remove';

  @override
  String get grantNovel => 'Novel';

  @override
  String get tokenAdultAllowed => 'Explicit novels allowed';

  @override
  String get tokenAdultNot => 'Explicit novels not allowed';

  @override
  String get tokensNone => 'No tokens.';

  @override
  String get adminTitle => 'Administration';

  @override
  String get adminAudit => 'Changes';

  @override
  String get auditHint =>
      'Who changed the server\'s configuration, and which fields. Values and keys are never recorded.';

  @override
  String get auditNone => 'Nothing has been changed yet.';

  @override
  String auditBy(String name) {
    return 'by $name';
  }

  @override
  String get adminStatus => 'Status';

  @override
  String get statusHint =>
      'Whether the worker that runs jobs is there, how many jobs wait, and whether any model is set up.';

  @override
  String get statusRefresh => 'Refresh';

  @override
  String get statusWorkers => 'Workers';

  @override
  String statusNoWorkers(int seconds) {
    return 'No worker has reported in the last $seconds seconds, so a started job waits.';
  }

  @override
  String statusWorkerLine(String id, String version, String when) {
    return '$id: version $version, last seen $when';
  }

  @override
  String statusQueue(int queued, int running) {
    return '$queued waiting, $running running';
  }

  @override
  String get statusModels => 'Model setup';

  @override
  String get statusModelsOk => 'At least one tier is configured.';

  @override
  String get statusModelsNone => 'No tier is configured, so a job would fail.';

  @override
  String get statusModelsUnknown => 'This server cannot say.';

  @override
  String statusConfigVersion(int version) {
    return 'Configuration version $version';
  }

  @override
  String get bannerNoWorker =>
      'No worker is running, so jobs you start will wait.';

  @override
  String get bannerNoModels => 'No model is configured, so jobs would fail.';

  @override
  String get bannerStatus => 'Open status';

  @override
  String get bannerModels => 'Set up models';

  @override
  String get adminModels => 'Models';

  @override
  String get adminLimits => 'Limits';

  @override
  String get modelsHint =>
      'A tier is a list of models tried in order: the first is used and the rest are fallbacks. Roles use premium and economy by default; a novel can pick others.';

  @override
  String get modelsSourceDatabase =>
      'Saved on this server. The worker uses it for every job that starts from now on.';

  @override
  String get modelsSourceFile =>
      'Read from the server\'s models file. Saving here takes over from the file.';

  @override
  String get modelsSourceNone =>
      'Nothing is configured yet, so no job can run a model.';

  @override
  String get modelsSave => 'Save';

  @override
  String get modelsCheck => 'Check';

  @override
  String get modelsDiscard => 'Discard changes';

  @override
  String get modelsUseFile => 'Use the models file again';

  @override
  String get modelsUseFileConfirm =>
      'Forget the configuration saved on the server and use the models file again?';

  @override
  String get modelsImport => 'Import the models file';

  @override
  String get modelsUnsaved => 'Unsaved changes';

  @override
  String get modelsSaved => 'Saved. Jobs that start from now on use it.';

  @override
  String modelsImported(int created, int reused, int keys) {
    return 'Imported: $created new and $reused existing connections, $keys keys stored.';
  }

  @override
  String get tierEmpty => 'No model: this tier is not configured.';

  @override
  String get entryProvider => 'Connection';

  @override
  String get entryModel => 'Model';

  @override
  String get entryPriceRef => 'Price reference';

  @override
  String get entryPriceRefHint => 'provider:model in the price catalogue';

  @override
  String get entryRateIn => 'Input, USD per million tokens';

  @override
  String get entryRateOut => 'Output, USD per million tokens';

  @override
  String get entryPriceNote =>
      'Give a price reference, or both rates, unless the catalogue knows the model by this name.';

  @override
  String get entryUncensored =>
      'Allowed to write explicit fiction (your statement)';

  @override
  String get entryPrompted =>
      'The model ignores tool calls: ask for JSON in the prompt';

  @override
  String get entryUp => 'Move up';

  @override
  String get entryDown => 'Move down';

  @override
  String get entryRemove => 'Remove';

  @override
  String get entryAdd => 'Add a model';

  @override
  String get entryFirst => 'Tried first';

  @override
  String entryFallback(int n) {
    return 'Fallback $n';
  }

  @override
  String get errModelName => 'A name without spaces, up to 200 characters.';

  @override
  String get errPriceRef => 'Write it as provider:model, without spaces.';

  @override
  String get errRate =>
      'An amount such as 1.5, under 1,000,000, with at most six decimals.';

  @override
  String get errBothRates => 'Give both rates, or neither.';

  @override
  String get errPickConnection => 'Pick a connection.';

  @override
  String get embeddingTitle => 'Embedding model';

  @override
  String get embeddingHint =>
      'Used to find passages by meaning. The database column is 1024 wide, so the model must produce exactly 1024 numbers. Without one, novels run without vector recall.';

  @override
  String get embeddingUncensored => 'Explicit novels may use it for recall';

  @override
  String get embeddingAdd => 'Add an embedding model';

  @override
  String get embeddingRemove => 'Remove it';

  @override
  String get classifierTitle => 'Safety classifier';

  @override
  String get classifierHint =>
      'Optional. A model that reads the text before it is kept. It reads what the writer wrote, so it must be allowed to read explicit fiction.';

  @override
  String get classifierAdd => 'Add a classifier';

  @override
  String get findingsTitle => 'Findings';

  @override
  String get findingsNone => 'Nothing to report.';

  @override
  String get findingsBlocked =>
      'It cannot be saved until the errors are fixed.';

  @override
  String get sevError => 'Error';

  @override
  String get sevWarning => 'Warning';

  @override
  String get sevInfo => 'Note';

  @override
  String get systemHint =>
      'Limits the API applies to every caller. A change applies at once and again whenever the server starts.';

  @override
  String get systemRate => 'Requests a minute for one caller (0: no limit)';

  @override
  String get systemAuth =>
      'Failed sign-ins a minute for one address (0: no limit)';

  @override
  String get systemSaved => 'Saved. It applies now.';

  @override
  String get errLimit => 'A whole number from 0 to 1,000,000.';

  @override
  String get errConfigInvalid =>
      'The configuration cannot work, so it was not saved. See the findings.';

  @override
  String get errConfigExists => 'A configuration is saved already.';

  @override
  String get errNoModelsFile => 'This server has no models file to import.';

  @override
  String get errBatch => 'A number above 0 and at most 1, such as 0.5.';

  @override
  String get errDimension => 'A whole number from 1 to 65536.';

  @override
  String get entryAdvanced => 'More';

  @override
  String get entryBatch => 'Batch price share (1: the same price)';

  @override
  String get entryReasoning =>
      'Does the output count already include thinking?';

  @override
  String get reasonUnknown => 'Not known (thinking is added)';

  @override
  String get reasonYes => 'Yes';

  @override
  String get reasonNo => 'No';

  @override
  String get embeddingWidth => 'Width (numbers per passage)';

  @override
  String get adultConfirmTitle => 'This part of the app is for adults';

  @override
  String get adultConfirmBody =>
      'Novels rated explicit contain sexually explicit fiction. Continue only if you are 18 or older and it is legal where you are.';

  @override
  String get adultConfirmYes => 'I am 18 or older';

  @override
  String get adultBadge => '18+';

  @override
  String get adultHideLabel => 'Hide explicit novels in the library';

  @override
  String get adultHideNote =>
      'They stay on the server and open from their address; they are only left out of the list on this device.';

  @override
  String get adultSettingsTitle => 'Explicit fiction';

  @override
  String get contentTitle => 'Content';

  @override
  String get contentRating => 'Rating';

  @override
  String get contentGenre => 'Genre';

  @override
  String get contentForm => 'Form';

  @override
  String get contentLanes => 'Themes you allow';

  @override
  String get contentLanesNote =>
      'Every theme is off unless you choose it, and a chosen one is allowed, never required. The ones you leave out are told to the writer as forbidden.';

  @override
  String get contentDialect => 'Dialect';

  @override
  String get contentDialogue => 'Dialogue';

  @override
  String get contentMinAge => 'Youngest age a character may have';

  @override
  String get contentMinAgeNote => '18 or more. It can only be raised later.';

  @override
  String get contentWords => 'Words per chapter (optional)';

  @override
  String get contentWordsLow => 'From';

  @override
  String get contentWordsHigh => 'To';

  @override
  String get errMinAge => 'A whole number from 18 to 99.';

  @override
  String get errWords => 'Give both, each a whole number from 1 to 100000.';

  @override
  String get ratingGeneral => 'General';

  @override
  String get ratingMature => 'Mature';

  @override
  String get ratingExplicit => 'Explicit';

  @override
  String get genreLiterary => 'Literary';

  @override
  String get genreErotica => 'Erotica';

  @override
  String get formNovel => 'Novel';

  @override
  String get formSerial => 'Serial';

  @override
  String get formOneShot => 'One-shot';

  @override
  String get laneHousehold => 'Household';

  @override
  String get laneStepFamily => 'Step-family';

  @override
  String get laneBloodRelation => 'Blood relation';

  @override
  String get laneNonConsent => 'Non-consent';

  @override
  String get lanePowerPlay => 'Power play';

  @override
  String get laneGroup => 'Group';

  @override
  String get laneSwap => 'Swap';

  @override
  String get laneExhibition => 'Exhibition';

  @override
  String get dialectEn => 'English';

  @override
  String get dialectBnBd => 'Bangladeshi Bangla';

  @override
  String get dialectBnKolkata => 'Kolkata Bangla';

  @override
  String get dialogueQuoted => 'Quoted';

  @override
  String get dialogueScript => 'Script (name- line)';

  @override
  String get contentEdit => 'Edit content';

  @override
  String contentSummary(String rating, String genre, String form) {
    return '$rating, $genre, $form';
  }

  @override
  String get errAdultDisabled => 'This server has explicit fiction turned off.';

  @override
  String get errConsentRequired =>
      'Your token is not allowed explicit novels. The server\'s owner can allow it under Admin, Access.';

  @override
  String get errContentLocked =>
      'The genre and rating cannot change once the story bible or an outline exists, and the youngest age can only be raised.';

  @override
  String get errNoUncensoredRoute =>
      'The configured models cannot write an explicit novel: every model tier it uses needs a model marked as allowed. The server\'s owner can set this under Admin, Models.';

  @override
  String get jobErrFloor =>
      'The text broke a rule that no setting turns off, so nothing was saved. Change the brief or the outline and try again.';

  @override
  String get jobErrFloorAge =>
      'A character has no clear adult age, or one under the youngest age you set. Give every character an age of 18 or more in the brief and try again.';

  @override
  String get jobErrFloorClassifier =>
      'The safety classifier did not answer, so nothing was kept. Check the classifier under Admin, Models.';

  @override
  String get heatLabel => 'Heat';

  @override
  String get heatNone => 'None planned';

  @override
  String heatLevel(int n) {
    return '$n';
  }

  @override
  String get heatNote =>
      '0 is none on the page; 3 is explicit; 4 is the peak of the story.';

  @override
  String adultHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count explicit novels are hidden on this device.',
      one: '1 explicit novel is hidden on this device.',
    );
    return '$_temp0';
  }

  @override
  String get adultGateBody =>
      'This novel is rated explicit. Confirm that you are 18 or older to open it.';

  @override
  String get searchLabel => 'Search or run a command';

  @override
  String get readerPrevChapter => 'Previous chapter';

  @override
  String get readerNextChapter => 'Next chapter';

  @override
  String get readerTextSmaller => 'Smaller text';

  @override
  String get readerTextLarger => 'Larger text';
}
