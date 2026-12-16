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
}
