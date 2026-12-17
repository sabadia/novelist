import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Novelist'**
  String get appName;

  /// No description provided for @connectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to a server'**
  String get connectTitle;

  /// No description provided for @connectIntro.
  ///
  /// In en, this message translates to:
  /// **'Novelist runs on a server you control. Enter its address, then sign in.'**
  String get connectIntro;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddress;

  /// No description provided for @serverAddressHint.
  ///
  /// In en, this message translates to:
  /// **'https://novelist.example'**
  String get serverAddressHint;

  /// No description provided for @serverNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get serverNameLabel;

  /// No description provided for @checkServer.
  ///
  /// In en, this message translates to:
  /// **'Check server'**
  String get checkServer;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get checking;

  /// No description provided for @savedServers.
  ///
  /// In en, this message translates to:
  /// **'Saved servers'**
  String get savedServers;

  /// No description provided for @forgetServer.
  ///
  /// In en, this message translates to:
  /// **'Forget this server'**
  String get forgetServer;

  /// No description provided for @urlEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter the server\'s address.'**
  String get urlEmpty;

  /// No description provided for @urlBadScheme.
  ///
  /// In en, this message translates to:
  /// **'Use an address that starts with http:// or https://.'**
  String get urlBadScheme;

  /// No description provided for @urlNoHost.
  ///
  /// In en, this message translates to:
  /// **'The address has no server name in it.'**
  String get urlNoHost;

  /// No description provided for @urlMalformed.
  ///
  /// In en, this message translates to:
  /// **'That is not a valid address.'**
  String get urlMalformed;

  /// No description provided for @urlInsecure.
  ///
  /// In en, this message translates to:
  /// **'This address uses plain http. Your token and your writing would cross the network unencrypted. Use https unless the server is on your own network.'**
  String get urlInsecure;

  /// No description provided for @checkOk.
  ///
  /// In en, this message translates to:
  /// **'Connected to Novelist {version}.'**
  String checkOk(String version);

  /// No description provided for @checkOkNoVersion.
  ///
  /// In en, this message translates to:
  /// **'Connected. This server is older than 1.0.2 and did not report its version.'**
  String get checkOkNoVersion;

  /// No description provided for @checkNotReady.
  ///
  /// In en, this message translates to:
  /// **'The server is running but not ready: {reasons}. Sign-in may fail until it is.'**
  String checkNotReady(String reasons);

  /// No description provided for @compatAppTooOld.
  ///
  /// In en, this message translates to:
  /// **'This server needs app version {version} or newer. Update the app.'**
  String compatAppTooOld(String version);

  /// No description provided for @compatAppNewer.
  ///
  /// In en, this message translates to:
  /// **'This app is newer than the server knows. It may work, but update the server when you can.'**
  String get compatAppNewer;

  /// No description provided for @compatDifferentApi.
  ///
  /// In en, this message translates to:
  /// **'This server uses a different API version ({version}), which this app cannot talk to.'**
  String compatDifferentApi(String version);

  /// No description provided for @signInWithToken.
  ///
  /// In en, this message translates to:
  /// **'Token'**
  String get signInWithToken;

  /// No description provided for @signInWithPairing.
  ///
  /// In en, this message translates to:
  /// **'Pairing code'**
  String get signInWithPairing;

  /// No description provided for @tokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Access token'**
  String get tokenLabel;

  /// No description provided for @tokenHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the token the server owner gave you (it starts with nvl_).'**
  String get tokenHint;

  /// No description provided for @tokenEmpty.
  ///
  /// In en, this message translates to:
  /// **'Paste a token.'**
  String get tokenEmpty;

  /// No description provided for @pairingLabel.
  ///
  /// In en, this message translates to:
  /// **'Pairing code'**
  String get pairingLabel;

  /// No description provided for @pairingHint.
  ///
  /// In en, this message translates to:
  /// **'Ten letters and digits, like K7M2P-9QXDT. It works once, for ten minutes.'**
  String get pairingHint;

  /// No description provided for @pairingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter the pairing code.'**
  String get pairingEmpty;

  /// No description provided for @pairingShape.
  ///
  /// In en, this message translates to:
  /// **'A pairing code is ten letters and digits.'**
  String get pairingShape;

  /// No description provided for @rememberOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Remember me on this device'**
  String get rememberOnDevice;

  /// No description provided for @rememberWebWarning.
  ///
  /// In en, this message translates to:
  /// **'In a browser the saved token is only lightly protected. Leave this off on a shared computer.'**
  String get rememberWebWarning;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get signingIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signedOutTokenRejected.
  ///
  /// In en, this message translates to:
  /// **'The server no longer accepts your token. It may have been revoked or expired. Sign in again.'**
  String get signedOutTokenRejected;

  /// No description provided for @signedOutServerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach {server} to sign you in. Your token is still saved.'**
  String signedOutServerUnavailable(String server);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @requestId.
  ///
  /// In en, this message translates to:
  /// **'Request id: {id}'**
  String requestId(String id);

  /// No description provided for @errUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check the address, that the server is running, and your network.'**
  String get errUnreachable;

  /// No description provided for @errTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to answer.'**
  String get errTimeout;

  /// No description provided for @errCertificate.
  ///
  /// In en, this message translates to:
  /// **'The server\'s security certificate was refused. Check the address, or ask the server\'s owner to fix the certificate.'**
  String get errCertificate;

  /// No description provided for @errMixedContent.
  ///
  /// In en, this message translates to:
  /// **'A page opened over https cannot talk to an http server. Use the server\'s https address.'**
  String get errMixedContent;

  /// No description provided for @errUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'The server does not accept this token.'**
  String get errUnauthenticated;

  /// No description provided for @errTokenInvalid.
  ///
  /// In en, this message translates to:
  /// **'That token is not valid. It may be mistyped, revoked or expired.'**
  String get errTokenInvalid;

  /// No description provided for @errPairInvalid.
  ///
  /// In en, this message translates to:
  /// **'That pairing code is not valid. It may be mistyped, already used, or older than ten minutes. Ask for a new one.'**
  String get errPairInvalid;

  /// No description provided for @errForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your token\'s role does not allow this.'**
  String get errForbidden;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'That does not exist, or you cannot see it.'**
  String get errNotFound;

  /// No description provided for @errConflict.
  ///
  /// In en, this message translates to:
  /// **'That conflicts with the current state, for example a job is already running.'**
  String get errConflict;

  /// No description provided for @errStale.
  ///
  /// In en, this message translates to:
  /// **'This changed since you opened it. Reload to see the latest version.'**
  String get errStale;

  /// No description provided for @errGone.
  ///
  /// In en, this message translates to:
  /// **'That is gone, for example an export that expired.'**
  String get errGone;

  /// No description provided for @errInvalid.
  ///
  /// In en, this message translates to:
  /// **'Some of what you entered is not valid.'**
  String get errInvalid;

  /// No description provided for @errRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again in {seconds} seconds.'**
  String errRateLimited(int seconds);

  /// No description provided for @errRateLimitedNoWait.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Wait a moment and try again.'**
  String get errRateLimitedNoWait;

  /// No description provided for @errServer.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem. Try again in a moment.'**
  String get errServer;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errUnknown;

  /// No description provided for @homeSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name} ({role})'**
  String homeSignedInAs(String name, String role);

  /// No description provided for @roleViewer.
  ///
  /// In en, this message translates to:
  /// **'viewer'**
  String get roleViewer;

  /// No description provided for @roleEditor.
  ///
  /// In en, this message translates to:
  /// **'editor'**
  String get roleEditor;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'owner'**
  String get roleOwner;

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @emptyDefault.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get emptyDefault;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingLabel;

  /// No description provided for @navNovels.
  ///
  /// In en, this message translates to:
  /// **'Novels'**
  String get navNovels;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search or run a command…'**
  String get searchPlaceholder;

  /// No description provided for @commandPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Command palette'**
  String get commandPaletteTitle;

  /// No description provided for @commandNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching command.'**
  String get commandNoResults;

  /// No description provided for @commandGoNovels.
  ///
  /// In en, this message translates to:
  /// **'Go to novels'**
  String get commandGoNovels;

  /// No description provided for @commandGoSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get commandGoSettings;

  /// No description provided for @commandThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Use the system theme'**
  String get commandThemeSystem;

  /// No description provided for @commandThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Use the light theme'**
  String get commandThemeLight;

  /// No description provided for @commandThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Use the dark theme'**
  String get commandThemeDark;

  /// No description provided for @commandSwitchServer.
  ///
  /// In en, this message translates to:
  /// **'Switch server'**
  String get commandSwitchServer;

  /// No description provided for @novelsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your novels will be listed here.'**
  String get novelsPlaceholder;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @modeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get modeSystem;

  /// No description provided for @modeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get modeLight;

  /// No description provided for @modeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get modeDark;

  /// No description provided for @accentTitle.
  ///
  /// In en, this message translates to:
  /// **'Accent colour'**
  String get accentTitle;

  /// No description provided for @accentSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get accentSystem;

  /// No description provided for @accentMonochrome.
  ///
  /// In en, this message translates to:
  /// **'Black and white'**
  String get accentMonochrome;

  /// No description provided for @accentCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get accentCustom;

  /// No description provided for @accentHexLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour (hex, like 7C3AED)'**
  String get accentHexLabel;

  /// No description provided for @accentHexInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter six hex digits, like 7C3AED.'**
  String get accentHexInvalid;

  /// No description provided for @accentAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Adjusted slightly so text on it stays readable.'**
  String get accentAdjusted;

  /// No description provided for @accentNoSystem.
  ///
  /// In en, this message translates to:
  /// **'This device gives no system colour, so black and white is used.'**
  String get accentNoSystem;

  /// No description provided for @accentBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// No description provided for @accentGray.
  ///
  /// In en, this message translates to:
  /// **'Gray'**
  String get accentGray;

  /// No description provided for @accentGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get accentGreen;

  /// No description provided for @accentNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get accentNeutral;

  /// No description provided for @accentOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get accentOrange;

  /// No description provided for @accentRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get accentRed;

  /// No description provided for @accentRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get accentRose;

  /// No description provided for @accentSlate.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get accentSlate;

  /// No description provided for @accentStone.
  ///
  /// In en, this message translates to:
  /// **'Stone'**
  String get accentStone;

  /// No description provided for @accentViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get accentViolet;

  /// No description provided for @accentYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get accentYellow;

  /// No description provided for @accentZinc.
  ///
  /// In en, this message translates to:
  /// **'Zinc'**
  String get accentZinc;

  /// No description provided for @densityTitle.
  ///
  /// In en, this message translates to:
  /// **'Density'**
  String get densityTitle;

  /// No description provided for @densityComfortable.
  ///
  /// In en, this message translates to:
  /// **'Comfortable'**
  String get densityComfortable;

  /// No description provided for @densityCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get densityCompact;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageBangla.
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get languageBangla;

  /// No description provided for @serversTitle.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get serversTitle;

  /// No description provided for @serverInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get serverInUse;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @appVersionLine.
  ///
  /// In en, this message translates to:
  /// **'App version {version}'**
  String appVersionLine(String version);

  /// No description provided for @serverVersionLine.
  ///
  /// In en, this message translates to:
  /// **'Server version {version}'**
  String serverVersionLine(String version);

  /// No description provided for @novelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Novels'**
  String get novelsTitle;

  /// No description provided for @newNovel.
  ///
  /// In en, this message translates to:
  /// **'New novel'**
  String get newNovel;

  /// No description provided for @novelsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no novels yet. Create one to begin.'**
  String get novelsEmpty;

  /// No description provided for @novelsEmptyViewer.
  ///
  /// In en, this message translates to:
  /// **'No novel has been shared with you yet.'**
  String get novelsEmptyViewer;

  /// No description provided for @novelTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get novelTitleLabel;

  /// No description provided for @novelLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language of the novel'**
  String get novelLanguageLabel;

  /// No description provided for @novelLanguageNote.
  ///
  /// In en, this message translates to:
  /// **'Set once, when the novel is created.'**
  String get novelLanguageNote;

  /// No description provided for @novelPremiseLabel.
  ///
  /// In en, this message translates to:
  /// **'Premise'**
  String get novelPremiseLabel;

  /// No description provided for @novelPremiseHint.
  ///
  /// In en, this message translates to:
  /// **'What the novel is about, in a few paragraphs.'**
  String get novelPremiseHint;

  /// No description provided for @novelStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Style guide'**
  String get novelStyleLabel;

  /// No description provided for @novelStyleHint.
  ///
  /// In en, this message translates to:
  /// **'Voice, point of view, tense, tone, words to avoid.'**
  String get novelStyleHint;

  /// No description provided for @novelLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get novelLanguageEn;

  /// No description provided for @novelLanguageBn.
  ///
  /// In en, this message translates to:
  /// **'Bangla'**
  String get novelLanguageBn;

  /// No description provided for @createNovel.
  ///
  /// In en, this message translates to:
  /// **'Create novel'**
  String get createNovel;

  /// No description provided for @creating.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get creating;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get saved;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This is required.'**
  String get fieldRequired;

  /// No description provided for @fieldTooLong.
  ///
  /// In en, this message translates to:
  /// **'At most {max} characters ({count} entered).'**
  String fieldTooLong(int max, int count);

  /// No description provided for @charCount.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String charCount(int count, int max);

  /// No description provided for @tabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// No description provided for @tabBrief.
  ///
  /// In en, this message translates to:
  /// **'Brief'**
  String get tabBrief;

  /// No description provided for @backToNovels.
  ///
  /// In en, this message translates to:
  /// **'All novels'**
  String get backToNovels;

  /// No description provided for @statChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get statChapters;

  /// No description provided for @statScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get statScenes;

  /// No description provided for @statWritten.
  ///
  /// In en, this message translates to:
  /// **'Scenes written'**
  String get statWritten;

  /// No description provided for @statWords.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get statWords;

  /// No description provided for @statStale.
  ///
  /// In en, this message translates to:
  /// **'Scenes to review'**
  String get statStale;

  /// No description provided for @statSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get statSpent;

  /// No description provided for @statBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget left'**
  String get statBudget;

  /// No description provided for @statNoBudget.
  ///
  /// In en, this message translates to:
  /// **'No cap'**
  String get statNoBudget;

  /// No description provided for @progressLabel.
  ///
  /// In en, this message translates to:
  /// **'{written} of {total} scenes written'**
  String progressLabel(int written, int total);

  /// No description provided for @runningJob.
  ///
  /// In en, this message translates to:
  /// **'A job is running: {kind}'**
  String runningJob(String kind);

  /// No description provided for @jobPaused.
  ///
  /// In en, this message translates to:
  /// **'A job is paused: {status}'**
  String jobPaused(String status);

  /// No description provided for @noJobs.
  ///
  /// In en, this message translates to:
  /// **'No job is running.'**
  String get noJobs;

  /// No description provided for @deleteNovel.
  ///
  /// In en, this message translates to:
  /// **'Delete novel'**
  String get deleteNovel;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}”?'**
  String deleteTitle(String title);

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes the novel with its chapters, every revision of its prose, its canon, jobs and exports. It cannot be undone.'**
  String get deleteBody;

  /// No description provided for @deleteTypeToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type the title to confirm.'**
  String get deleteTypeToConfirm;

  /// No description provided for @deleteConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get deleteConfirmButton;

  /// No description provided for @deleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get deleting;

  /// No description provided for @errJobRunning.
  ///
  /// In en, this message translates to:
  /// **'A job is working on this novel. Wait for it to finish or cancel it first.'**
  String get errJobRunning;

  /// No description provided for @readOnlyNovel.
  ///
  /// In en, this message translates to:
  /// **'You can read this novel but not change it.'**
  String get readOnlyNovel;

  /// No description provided for @changedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Someone changed this novel while you were editing. Reload to see their version; your text is still in the form.'**
  String get changedElsewhere;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @tabOutline.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get tabOutline;

  /// No description provided for @outlineNoReorder.
  ///
  /// In en, this message translates to:
  /// **'Chapters and scenes are added at the end. Reordering is not available yet.'**
  String get outlineNoReorder;

  /// No description provided for @addChapter.
  ///
  /// In en, this message translates to:
  /// **'Add chapter'**
  String get addChapter;

  /// No description provided for @addScene.
  ///
  /// In en, this message translates to:
  /// **'Add scene'**
  String get addScene;

  /// No description provided for @addSceneNote.
  ///
  /// In en, this message translates to:
  /// **'Scenes can only be added to the last chapter.'**
  String get addSceneNote;

  /// No description provided for @chapterLabel.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String chapterLabel(int number);

  /// No description provided for @chapterTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Chapter title'**
  String get chapterTitleLabel;

  /// No description provided for @chapterOutlineLabel.
  ///
  /// In en, this message translates to:
  /// **'What happens in this chapter'**
  String get chapterOutlineLabel;

  /// No description provided for @editChapter.
  ///
  /// In en, this message translates to:
  /// **'Edit chapter'**
  String get editChapter;

  /// No description provided for @newChapter.
  ///
  /// In en, this message translates to:
  /// **'New chapter'**
  String get newChapter;

  /// No description provided for @untitledChapter.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitledChapter;

  /// No description provided for @sceneLabel.
  ///
  /// In en, this message translates to:
  /// **'Scene {number}'**
  String sceneLabel(int number);

  /// No description provided for @sceneBriefLabel.
  ///
  /// In en, this message translates to:
  /// **'What happens in this scene'**
  String get sceneBriefLabel;

  /// No description provided for @editScene.
  ///
  /// In en, this message translates to:
  /// **'Edit scene'**
  String get editScene;

  /// No description provided for @newScene.
  ///
  /// In en, this message translates to:
  /// **'New scene'**
  String get newScene;

  /// No description provided for @sceneWritten.
  ///
  /// In en, this message translates to:
  /// **'Written'**
  String get sceneWritten;

  /// No description provided for @sceneNotWritten.
  ///
  /// In en, this message translates to:
  /// **'Not written'**
  String get sceneNotWritten;

  /// No description provided for @sceneStale.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get sceneStale;

  /// No description provided for @summaryStale.
  ///
  /// In en, this message translates to:
  /// **'Summary out of date'**
  String get summaryStale;

  /// No description provided for @outlineEmpty.
  ///
  /// In en, this message translates to:
  /// **'This novel has no chapters yet.'**
  String get outlineEmpty;

  /// No description provided for @outlineBusy.
  ///
  /// In en, this message translates to:
  /// **'A job is working on this novel, so chapters and scenes cannot be added right now.'**
  String get outlineBusy;

  /// No description provided for @expand.
  ///
  /// In en, this message translates to:
  /// **'Show scenes'**
  String get expand;

  /// No description provided for @collapse.
  ///
  /// In en, this message translates to:
  /// **'Hide scenes'**
  String get collapse;

  /// No description provided for @scenesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} scenes'**
  String scenesCount(int count);

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @tabRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get tabRead;

  /// No description provided for @readEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been written yet.'**
  String get readEmpty;

  /// No description provided for @readSceneNotWritten.
  ///
  /// In en, this message translates to:
  /// **'This scene has not been written yet.'**
  String get readSceneNotWritten;

  /// No description provided for @readFontSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get readFontSize;

  /// No description provided for @readWidth.
  ///
  /// In en, this message translates to:
  /// **'Line width'**
  String get readWidth;

  /// No description provided for @readNarrow.
  ///
  /// In en, this message translates to:
  /// **'Narrow'**
  String get readNarrow;

  /// No description provided for @readMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get readMedium;

  /// No description provided for @readWide.
  ///
  /// In en, this message translates to:
  /// **'Wide'**
  String get readWide;

  /// No description provided for @readLoadError.
  ///
  /// In en, this message translates to:
  /// **'This scene could not be loaded.'**
  String get readLoadError;

  /// No description provided for @words.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String words(int count);

  /// No description provided for @tabWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get tabWrite;

  /// No description provided for @writePickScene.
  ///
  /// In en, this message translates to:
  /// **'Choose a scene to write'**
  String get writePickScene;

  /// No description provided for @writeNoScenes.
  ///
  /// In en, this message translates to:
  /// **'Add a chapter and a scene in the outline first.'**
  String get writeNoScenes;

  /// No description provided for @writeBrief.
  ///
  /// In en, this message translates to:
  /// **'Brief: {brief}'**
  String writeBrief(String brief);

  /// No description provided for @writeBriefEmpty.
  ///
  /// In en, this message translates to:
  /// **'This scene has no brief.'**
  String get writeBriefEmpty;

  /// No description provided for @writeNotWrittenYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing is written for this scene yet. What you save becomes its first revision.'**
  String get writeNotWrittenYet;

  /// No description provided for @writeSave.
  ///
  /// In en, this message translates to:
  /// **'Save revision'**
  String get writeSave;

  /// No description provided for @writeSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get writeSaving;

  /// No description provided for @writeSavedAs.
  ///
  /// In en, this message translates to:
  /// **'Saved as a new revision ({words} words).'**
  String writeSavedAs(int words);

  /// No description provided for @writeUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get writeUnsaved;

  /// No description provided for @writeNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No changes to save.'**
  String get writeNoChanges;

  /// No description provided for @writeEmpty.
  ///
  /// In en, this message translates to:
  /// **'The text cannot be empty.'**
  String get writeEmpty;

  /// No description provided for @writeTooLong.
  ///
  /// In en, this message translates to:
  /// **'The text is too long: {count} of at most {max} characters.'**
  String writeTooLong(int count, int max);

  /// No description provided for @writeDraftKept.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes from earlier on this scene.'**
  String get writeDraftKept;

  /// No description provided for @writeDraftRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore them'**
  String get writeDraftRestore;

  /// No description provided for @writeDraftDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard them'**
  String get writeDraftDiscard;

  /// No description provided for @writeReadOnly.
  ///
  /// In en, this message translates to:
  /// **'You can read this scene but not change it.'**
  String get writeReadOnly;

  /// No description provided for @writeWordsChars.
  ///
  /// In en, this message translates to:
  /// **'{words} words · {chars} characters'**
  String writeWordsChars(int words, int chars);

  /// No description provided for @conflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone changed this scene'**
  String get conflictTitle;

  /// No description provided for @conflictBody.
  ///
  /// In en, this message translates to:
  /// **'The scene was saved by someone else (or by a job) while you were writing. Below is what changed between their version and yours.'**
  String get conflictBody;

  /// No description provided for @conflictKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get conflictKeepMine;

  /// No description provided for @conflictKeepMineNote.
  ///
  /// In en, this message translates to:
  /// **'Saves yours on top of theirs. Theirs stays in the history.'**
  String get conflictKeepMineNote;

  /// No description provided for @conflictTakeTheirs.
  ///
  /// In en, this message translates to:
  /// **'Take theirs'**
  String get conflictTakeTheirs;

  /// No description provided for @conflictTakeTheirsNote.
  ///
  /// In en, this message translates to:
  /// **'Discards what you typed.'**
  String get conflictTakeTheirsNote;

  /// No description provided for @conflictKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get conflictKeepEditing;

  /// No description provided for @conflictLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading their version…'**
  String get conflictLoading;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No revisions yet.'**
  String get historyEmpty;

  /// No description provided for @historyCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get historyCurrent;

  /// No description provided for @historyStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step}'**
  String historyStep(int step);

  /// No description provided for @authorModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get authorModel;

  /// No description provided for @authorHuman.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get authorHuman;

  /// No description provided for @historyShowChanges.
  ///
  /// In en, this message translates to:
  /// **'Show changes'**
  String get historyShowChanges;

  /// No description provided for @historyHideChanges.
  ///
  /// In en, this message translates to:
  /// **'Hide changes'**
  String get historyHideChanges;

  /// No description provided for @historyRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore this version'**
  String get historyRestore;

  /// No description provided for @historyRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored as a new revision.'**
  String get historyRestored;

  /// No description provided for @historyFirst.
  ///
  /// In en, this message translates to:
  /// **'First revision'**
  String get historyFirst;

  /// No description provided for @historyNoChange.
  ///
  /// In en, this message translates to:
  /// **'Same as the version before it.'**
  String get historyNoChange;

  /// No description provided for @diffAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get diffAdded;

  /// No description provided for @diffRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get diffRemoved;

  /// No description provided for @diffSummary.
  ///
  /// In en, this message translates to:
  /// **'{added} words added, {removed} words removed'**
  String diffSummary(int added, int removed);

  /// No description provided for @reviseButton.
  ///
  /// In en, this message translates to:
  /// **'Update canon from my edit'**
  String get reviseButton;

  /// No description provided for @reviseTitle.
  ///
  /// In en, this message translates to:
  /// **'Update canon from this scene?'**
  String get reviseTitle;

  /// No description provided for @reviseBody.
  ///
  /// In en, this message translates to:
  /// **'Starts a job that reads the scene as it is now and brings the story\'s facts in line with it. It uses the language model, so it costs money.'**
  String get reviseBody;

  /// No description provided for @reviseBudgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Spending limit for this job (USD, optional)'**
  String get reviseBudgetLabel;

  /// No description provided for @reviseStart.
  ///
  /// In en, this message translates to:
  /// **'Start the job'**
  String get reviseStart;

  /// No description provided for @reviseStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get reviseStarting;

  /// No description provided for @reviseStarted.
  ///
  /// In en, this message translates to:
  /// **'The job was started. Its progress will appear under Jobs.'**
  String get reviseStarted;

  /// No description provided for @reviseNeedsSave.
  ///
  /// In en, this message translates to:
  /// **'Save your changes first: the job reads the saved scene.'**
  String get reviseNeedsSave;

  /// No description provided for @moneyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 1.50 (up to 9999.999999, at most six decimals).'**
  String get moneyInvalid;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @tabJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get tabJobs;

  /// No description provided for @jobTitle.
  ///
  /// In en, this message translates to:
  /// **'{kind} job'**
  String jobTitle(String kind);

  /// No description provided for @kindSetup.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get kindSetup;

  /// No description provided for @kindGenerate.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get kindGenerate;

  /// No description provided for @kindExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get kindExport;

  /// No description provided for @kindRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get kindRepair;

  /// No description provided for @kindRevise.
  ///
  /// In en, this message translates to:
  /// **'Re-read'**
  String get kindRevise;

  /// No description provided for @statusQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting to start'**
  String get statusQueued;

  /// No description provided for @statusRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get statusRunning;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your approval'**
  String get statusWaiting;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused: spending limit'**
  String get statusPaused;

  /// No description provided for @statusSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get statusSucceeded;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @gateBibleName.
  ///
  /// In en, this message translates to:
  /// **'the story bible'**
  String get gateBibleName;

  /// No description provided for @gateOutlineName.
  ///
  /// In en, this message translates to:
  /// **'the outline'**
  String get gateOutlineName;

  /// No description provided for @gateSceneName.
  ///
  /// In en, this message translates to:
  /// **'the next scene'**
  String get gateSceneName;

  /// No description provided for @gateChapterName.
  ///
  /// In en, this message translates to:
  /// **'the chapter'**
  String get gateChapterName;

  /// No description provided for @gateTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve {gate}?'**
  String gateTitle(String gate);

  /// No description provided for @gateBibleBody.
  ///
  /// In en, this message translates to:
  /// **'The story bible is written: the characters, places and facts the novel will follow. Approve it to continue with the outline.'**
  String get gateBibleBody;

  /// No description provided for @gateOutlineBody.
  ///
  /// In en, this message translates to:
  /// **'The chapter outline is written. Read it, change what you like, then approve it.'**
  String get gateOutlineBody;

  /// No description provided for @gateSceneBody.
  ///
  /// In en, this message translates to:
  /// **'The job is waiting before or after a scene. Read or write it, then approve to continue.'**
  String get gateSceneBody;

  /// No description provided for @gateChapterBody.
  ///
  /// In en, this message translates to:
  /// **'A chapter is finished. Read it, then approve to continue.'**
  String get gateChapterBody;

  /// No description provided for @gateUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'The job is waiting for approval, but this server does not say which. Use the command line to approve it.'**
  String get gateUnknownBody;

  /// No description provided for @gateReview.
  ///
  /// In en, this message translates to:
  /// **'Review it'**
  String get gateReview;

  /// No description provided for @gateApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve and continue'**
  String get gateApprove;

  /// No description provided for @gateDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get gateDecline;

  /// No description provided for @gateSent.
  ///
  /// In en, this message translates to:
  /// **'Your answer was sent. Waiting for the worker.'**
  String get gateSent;

  /// No description provided for @declineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline and stop the job?'**
  String get declineTitle;

  /// No description provided for @declineBody.
  ///
  /// In en, this message translates to:
  /// **'The job ends as cancelled. Work already written stays.'**
  String get declineBody;

  /// No description provided for @jobCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel job'**
  String get jobCancel;

  /// No description provided for @jobCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this job?'**
  String get jobCancelTitle;

  /// No description provided for @jobCancelBody.
  ///
  /// In en, this message translates to:
  /// **'The job stops before its next step. Work already written stays, and what was spent is spent.'**
  String get jobCancelBody;

  /// No description provided for @jobCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel it'**
  String get jobCancelConfirm;

  /// No description provided for @jobKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it running'**
  String get jobKeep;

  /// No description provided for @jobResume.
  ///
  /// In en, this message translates to:
  /// **'Resume job'**
  String get jobResume;

  /// No description provided for @jobStopped.
  ///
  /// In en, this message translates to:
  /// **'This job stopped with the error code {code}.'**
  String jobStopped(String code);

  /// No description provided for @budgetPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'The spending limit was reached'**
  String get budgetPausedTitle;

  /// No description provided for @budgetPausedBody.
  ///
  /// In en, this message translates to:
  /// **'This job has spent {spent}. Raise its limit to continue, or cancel it. If the limit reached is the novel\'s, raise that one in the novel\'s settings.'**
  String budgetPausedBody(String spent);

  /// No description provided for @budgetNewLimit.
  ///
  /// In en, this message translates to:
  /// **'New limit for this job (USD)'**
  String get budgetNewLimit;

  /// No description provided for @budgetRaise.
  ///
  /// In en, this message translates to:
  /// **'Raise the limit and continue'**
  String get budgetRaise;

  /// No description provided for @liveConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get liveConnecting;

  /// No description provided for @liveNow.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveNow;

  /// No description provided for @liveReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get liveReconnecting;

  /// No description provided for @livePolling.
  ///
  /// In en, this message translates to:
  /// **'Checking every few seconds'**
  String get livePolling;

  /// No description provided for @liveEnded.
  ///
  /// In en, this message translates to:
  /// **'Finished following'**
  String get liveEnded;

  /// No description provided for @liveRefused.
  ///
  /// In en, this message translates to:
  /// **'The live updates were refused. Reload to try again.'**
  String get liveRefused;

  /// No description provided for @jobProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get jobProgress;

  /// No description provided for @jobNoEvents.
  ///
  /// In en, this message translates to:
  /// **'Nothing has happened yet.'**
  String get jobNoEvents;

  /// No description provided for @eventStatus.
  ///
  /// In en, this message translates to:
  /// **'Now: {status}'**
  String eventStatus(String status);

  /// No description provided for @eventBible.
  ///
  /// In en, this message translates to:
  /// **'Story bible written: {characters} characters, {facts} facts'**
  String eventBible(int characters, int facts);

  /// No description provided for @eventOutline.
  ///
  /// In en, this message translates to:
  /// **'Outline written: {chapters} chapters, {scenes} scenes'**
  String eventOutline(int chapters, int scenes);

  /// No description provided for @eventSceneCommitted.
  ///
  /// In en, this message translates to:
  /// **'Scene {number} written: {words} words'**
  String eventSceneCommitted(int number, int words);

  /// No description provided for @eventSceneEdited.
  ///
  /// In en, this message translates to:
  /// **'Scene {number} revised by the editor: {words} words'**
  String eventSceneEdited(int number, int words);

  /// No description provided for @eventSceneNotes.
  ///
  /// In en, this message translates to:
  /// **'{repairs} repairs, {unresolved} unresolved'**
  String eventSceneNotes(int repairs, int unresolved);

  /// No description provided for @eventSceneRevised.
  ///
  /// In en, this message translates to:
  /// **'Scene {number} re-read: {added} facts added, {retracted} retracted, {stale} later scenes to review'**
  String eventSceneRevised(int number, int added, int retracted, int stale);

  /// No description provided for @eventRepair.
  ///
  /// In en, this message translates to:
  /// **'A repair is proposed for scene {number}'**
  String eventRepair(int number);

  /// No description provided for @eventExport.
  ///
  /// In en, this message translates to:
  /// **'The {format} export is ready'**
  String eventExport(String format);

  /// No description provided for @eventPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused: the spending limit was reached'**
  String get eventPaused;

  /// No description provided for @jobNone.
  ///
  /// In en, this message translates to:
  /// **'No jobs have run for this novel yet.'**
  String get jobNone;

  /// No description provided for @jobOpen.
  ///
  /// In en, this message translates to:
  /// **'Open job'**
  String get jobOpen;

  /// No description provided for @jobSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent on this job: {spent}'**
  String jobSpent(String spent);

  /// No description provided for @setupButton.
  ///
  /// In en, this message translates to:
  /// **'Set up this novel'**
  String get setupButton;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up the novel'**
  String get setupTitle;

  /// No description provided for @setupBody.
  ///
  /// In en, this message translates to:
  /// **'A job writes the story bible (characters, places, rules) and then an outline of chapters and scenes from your brief. It uses the language model, so it costs money.'**
  String get setupBody;

  /// No description provided for @setupBriefLabel.
  ///
  /// In en, this message translates to:
  /// **'What the novel is about'**
  String get setupBriefLabel;

  /// No description provided for @setupChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get setupChapters;

  /// No description provided for @setupScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes per chapter'**
  String get setupScenes;

  /// No description provided for @setupGateBible.
  ///
  /// In en, this message translates to:
  /// **'Pause for my approval after the story bible'**
  String get setupGateBible;

  /// No description provided for @setupGateOutline.
  ///
  /// In en, this message translates to:
  /// **'Pause for my approval after the outline'**
  String get setupGateOutline;

  /// No description provided for @jobBudgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Spending limit for this job (USD, optional)'**
  String get jobBudgetLabel;

  /// No description provided for @setupStart.
  ///
  /// In en, this message translates to:
  /// **'Start setup'**
  String get setupStart;

  /// No description provided for @setupStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get setupStarting;

  /// No description provided for @setupViewerOnly.
  ///
  /// In en, this message translates to:
  /// **'Your role can watch jobs but not start them.'**
  String get setupViewerOnly;

  /// No description provided for @numberRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {min} to {max}.'**
  String numberRange(int min, int max);

  /// No description provided for @noModels.
  ///
  /// In en, this message translates to:
  /// **'The server has no model configured, so a job would fail. The server\'s owner must configure one first.'**
  String get noModels;

  /// No description provided for @noWorker.
  ///
  /// In en, this message translates to:
  /// **'No worker is running. The job will wait until one starts.'**
  String get noWorker;

  /// No description provided for @errJobNotStarted.
  ///
  /// In en, this message translates to:
  /// **'The job has not started yet, so there is nothing to answer.'**
  String get errJobNotStarted;

  /// No description provided for @errJobCannotResume.
  ///
  /// In en, this message translates to:
  /// **'This job cannot be resumed.'**
  String get errJobCannotResume;

  /// No description provided for @errJobState.
  ///
  /// In en, this message translates to:
  /// **'The job has moved on, so this can no longer be done.'**
  String get errJobState;

  /// No description provided for @errStillStarting.
  ///
  /// In en, this message translates to:
  /// **'The first request is still being handled. Try again in a moment.'**
  String get errStillStarting;

  /// No description provided for @errKeyReused.
  ///
  /// In en, this message translates to:
  /// **'That was already sent with different details. Try again.'**
  String get errKeyReused;

  /// No description provided for @errTierUnconfigured.
  ///
  /// In en, this message translates to:
  /// **'This novel asks for a model tier the server has not configured. Change it in the novel\'s model settings.'**
  String get errTierUnconfigured;

  /// No description provided for @errBudgetExceeded.
  ///
  /// In en, this message translates to:
  /// **'The spending limit does not allow this.'**
  String get errBudgetExceeded;

  /// No description provided for @jobErrOutput.
  ///
  /// In en, this message translates to:
  /// **'A model kept answering in a form that could not be used.'**
  String get jobErrOutput;

  /// No description provided for @jobErrRequest.
  ///
  /// In en, this message translates to:
  /// **'A request to the model failed and no fallback could answer.'**
  String get jobErrRequest;

  /// No description provided for @jobErrUnpriced.
  ///
  /// In en, this message translates to:
  /// **'A model has no known price, so its spending could not be limited.'**
  String get jobErrUnpriced;

  /// No description provided for @jobErrDraft.
  ///
  /// In en, this message translates to:
  /// **'The draft was rejected on every attempt, so nothing was saved.'**
  String get jobErrDraft;

  /// No description provided for @jobErrTier.
  ///
  /// In en, this message translates to:
  /// **'The novel asks for a model tier the server does not have.'**
  String get jobErrTier;

  /// No description provided for @jobErrEmbedding.
  ///
  /// In en, this message translates to:
  /// **'The model used to recall earlier passages failed.'**
  String get jobErrEmbedding;

  /// No description provided for @jobErrContext.
  ///
  /// In en, this message translates to:
  /// **'The facts this scene needs do not fit what the model can read at once.'**
  String get jobErrContext;

  /// No description provided for @jobErrInternal.
  ///
  /// In en, this message translates to:
  /// **'An unexpected failure.'**
  String get jobErrInternal;

  /// No description provided for @generateTitle.
  ///
  /// In en, this message translates to:
  /// **'Write scenes'**
  String get generateTitle;

  /// No description provided for @generateBody.
  ///
  /// In en, this message translates to:
  /// **'A job writes the prose of the outlined scenes, checking each against the story\'s facts. It uses the language model, so it costs money.'**
  String get generateBody;

  /// No description provided for @generateNoChapters.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to write yet: the novel has no chapters.'**
  String get generateNoChapters;

  /// No description provided for @generateAllChapters.
  ///
  /// In en, this message translates to:
  /// **'Write all chapters'**
  String get generateAllChapters;

  /// No description provided for @generateChapterRow.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}: {written} of {scenes} scenes written'**
  String generateChapterRow(int number, int written, int scenes);

  /// No description provided for @generatePickOne.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one chapter.'**
  String get generatePickOne;

  /// No description provided for @generateMode.
  ///
  /// In en, this message translates to:
  /// **'How much should it check in with you?'**
  String get generateMode;

  /// No description provided for @modeAutonomous.
  ///
  /// In en, this message translates to:
  /// **'On its own'**
  String get modeAutonomous;

  /// No description provided for @modeAutonomousHint.
  ///
  /// In en, this message translates to:
  /// **'Writes everything without stopping.'**
  String get modeAutonomousHint;

  /// No description provided for @modeGated.
  ///
  /// In en, this message translates to:
  /// **'Pause for approval'**
  String get modeGated;

  /// No description provided for @modeGatedHint.
  ///
  /// In en, this message translates to:
  /// **'Stops after each scene or chapter until you approve.'**
  String get modeGatedHint;

  /// No description provided for @modeCowrite.
  ///
  /// In en, this message translates to:
  /// **'Write together'**
  String get modeCowrite;

  /// No description provided for @modeCowriteHint.
  ///
  /// In en, this message translates to:
  /// **'Stops before each unwritten scene, so you can direct it or write it yourself. What you write is read, not replaced.'**
  String get modeCowriteHint;

  /// No description provided for @gateAfterScene.
  ///
  /// In en, this message translates to:
  /// **'Pause after each scene'**
  String get gateAfterScene;

  /// No description provided for @gateAfterChapter.
  ///
  /// In en, this message translates to:
  /// **'Pause after each chapter'**
  String get gateAfterChapter;

  /// No description provided for @generatePickGate.
  ///
  /// In en, this message translates to:
  /// **'Choose when to pause.'**
  String get generatePickGate;

  /// No description provided for @generateForceEditor.
  ///
  /// In en, this message translates to:
  /// **'Run the editor pass on every scene, even good ones'**
  String get generateForceEditor;

  /// No description provided for @generateStart.
  ///
  /// In en, this message translates to:
  /// **'Start writing'**
  String get generateStart;

  /// No description provided for @generateButton.
  ///
  /// In en, this message translates to:
  /// **'Write scenes'**
  String get generateButton;

  /// No description provided for @gateWrite.
  ///
  /// In en, this message translates to:
  /// **'Write or edit'**
  String get gateWrite;

  /// No description provided for @tabSpend.
  ///
  /// In en, this message translates to:
  /// **'Spend and models'**
  String get tabSpend;

  /// No description provided for @spendTitle.
  ///
  /// In en, this message translates to:
  /// **'What this novel has spent'**
  String get spendTitle;

  /// No description provided for @spendTotal.
  ///
  /// In en, this message translates to:
  /// **'Counted against the cap'**
  String get spendTotal;

  /// No description provided for @spendCap.
  ///
  /// In en, this message translates to:
  /// **'Cap'**
  String get spendCap;

  /// No description provided for @spendRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get spendRemaining;

  /// No description provided for @spendSettled.
  ///
  /// In en, this message translates to:
  /// **'Billed'**
  String get spendSettled;

  /// No description provided for @spendInFlight.
  ///
  /// In en, this message translates to:
  /// **'Reserved by a running job'**
  String get spendInFlight;

  /// No description provided for @spendUnresolved.
  ///
  /// In en, this message translates to:
  /// **'Possibly billed, never confirmed'**
  String get spendUnresolved;

  /// No description provided for @spendPerThousand.
  ///
  /// In en, this message translates to:
  /// **'Per 1,000 words'**
  String get spendPerThousand;

  /// No description provided for @spendByRole.
  ///
  /// In en, this message translates to:
  /// **'By role'**
  String get spendByRole;

  /// No description provided for @spendNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been spent yet.'**
  String get spendNone;

  /// No description provided for @spendRoleLine.
  ///
  /// In en, this message translates to:
  /// **'{calls, plural, =1{1 call} other{{calls} calls}}, {input} tokens in, {output} tokens out'**
  String spendRoleLine(int calls, String input, String output);

  /// No description provided for @novelSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending cap and models'**
  String get novelSettingsTitle;

  /// No description provided for @settingsOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only an owner of this novel can change these.'**
  String get settingsOwnerOnly;

  /// No description provided for @capLabel.
  ///
  /// In en, this message translates to:
  /// **'Cap on all spending for this novel (USD, empty for none)'**
  String get capLabel;

  /// No description provided for @capInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 5 or 12.50 (up to 999999.999999).'**
  String get capInvalid;

  /// No description provided for @capBelowSpent.
  ///
  /// In en, this message translates to:
  /// **'{spent} is already counted, so this cap stops all new work.'**
  String capBelowSpent(String spent);

  /// No description provided for @tiersTitle.
  ///
  /// In en, this message translates to:
  /// **'Which models each role uses'**
  String get tiersTitle;

  /// No description provided for @tierDefault.
  ///
  /// In en, this message translates to:
  /// **'Default ({tier})'**
  String tierDefault(String tier);

  /// No description provided for @tierPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get tierPremium;

  /// No description provided for @tierStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get tierStandard;

  /// No description provided for @tierEconomy.
  ///
  /// In en, this message translates to:
  /// **'Economy'**
  String get tierEconomy;

  /// No description provided for @tierLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get tierLocal;

  /// No description provided for @tierMissing.
  ///
  /// In en, this message translates to:
  /// **'{tier} (not configured)'**
  String tierMissing(String tier);

  /// No description provided for @tiersUnconfigured.
  ///
  /// In en, this message translates to:
  /// **'These roles would use a tier the server has not configured, so jobs would fail: {roles}.'**
  String tiersUnconfigured(String roles);

  /// No description provided for @tierModels.
  ///
  /// In en, this message translates to:
  /// **'{tier}: {models}'**
  String tierModels(String tier, String models);

  /// No description provided for @roleArchitect.
  ///
  /// In en, this message translates to:
  /// **'Story architect'**
  String get roleArchitect;

  /// No description provided for @roleOutliner.
  ///
  /// In en, this message translates to:
  /// **'Outliner'**
  String get roleOutliner;

  /// No description provided for @rolePlanner.
  ///
  /// In en, this message translates to:
  /// **'Scene planner'**
  String get rolePlanner;

  /// No description provided for @roleNovelist.
  ///
  /// In en, this message translates to:
  /// **'Novelist'**
  String get roleNovelist;

  /// No description provided for @roleExtractor.
  ///
  /// In en, this message translates to:
  /// **'Fact extractor'**
  String get roleExtractor;

  /// No description provided for @roleValidator.
  ///
  /// In en, this message translates to:
  /// **'Validator'**
  String get roleValidator;

  /// No description provided for @roleImpact.
  ///
  /// In en, this message translates to:
  /// **'Impact checker'**
  String get roleImpact;

  /// No description provided for @roleSummarizer.
  ///
  /// In en, this message translates to:
  /// **'Summarizer'**
  String get roleSummarizer;

  /// No description provided for @roleLineEditor.
  ///
  /// In en, this message translates to:
  /// **'Line editor'**
  String get roleLineEditor;

  /// No description provided for @spendOpen.
  ///
  /// In en, this message translates to:
  /// **'Open spending'**
  String get spendOpen;

  /// No description provided for @editorsOnly.
  ///
  /// In en, this message translates to:
  /// **'Spending is shown to editors and owners.'**
  String get editorsOnly;

  /// No description provided for @jobsHistory.
  ///
  /// In en, this message translates to:
  /// **'All jobs'**
  String get jobsHistory;

  /// No description provided for @jobsHistoryHide.
  ///
  /// In en, this message translates to:
  /// **'Back to the job'**
  String get jobsHistoryHide;

  /// No description provided for @jobsStartedAt.
  ///
  /// In en, this message translates to:
  /// **'Started {when}'**
  String jobsStartedAt(String when);

  /// No description provided for @tabBible.
  ///
  /// In en, this message translates to:
  /// **'Bible'**
  String get tabBible;

  /// No description provided for @bibleCharacters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get bibleCharacters;

  /// No description provided for @biblePlaces.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get biblePlaces;

  /// No description provided for @bibleItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get bibleItems;

  /// No description provided for @bibleGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get bibleGroups;

  /// No description provided for @bibleRules.
  ///
  /// In en, this message translates to:
  /// **'World rules'**
  String get bibleRules;

  /// No description provided for @bibleArcs.
  ///
  /// In en, this message translates to:
  /// **'Story arcs'**
  String get bibleArcs;

  /// No description provided for @bibleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get bibleAdd;

  /// No description provided for @bibleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get bibleEmpty;

  /// No description provided for @bibleNew.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get bibleNew;

  /// No description provided for @bibleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get bibleEdit;

  /// No description provided for @bibleDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get bibleDelete;

  /// No description provided for @bibleKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get bibleKindLabel;

  /// No description provided for @kindCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get kindCharacter;

  /// No description provided for @kindLocation.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get kindLocation;

  /// No description provided for @kindItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get kindItem;

  /// No description provided for @kindGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get kindGroup;

  /// No description provided for @bibleNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get bibleNameLabel;

  /// No description provided for @bibleAliasesLabel.
  ///
  /// In en, this message translates to:
  /// **'Other names, one per line'**
  String get bibleAliasesLabel;

  /// No description provided for @bibleAliasesTooMany.
  ///
  /// In en, this message translates to:
  /// **'At most {max} other names.'**
  String bibleAliasesTooMany(int max);

  /// No description provided for @bibleDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get bibleDescriptionLabel;

  /// No description provided for @bibleAliases.
  ///
  /// In en, this message translates to:
  /// **'Also: {names}'**
  String bibleAliases(String names);

  /// No description provided for @bibleDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String bibleDeleteTitle(String name);

  /// No description provided for @bibleDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the entry from the story bible. It cannot be undone.'**
  String get bibleDeleteBody;

  /// No description provided for @errEntityInUse.
  ///
  /// In en, this message translates to:
  /// **'The story\'s facts still refer to this, so it cannot be deleted.'**
  String get errEntityInUse;

  /// No description provided for @bibleLoadTheirs.
  ///
  /// In en, this message translates to:
  /// **'Load their version'**
  String get bibleLoadTheirs;

  /// No description provided for @bibleStale.
  ///
  /// In en, this message translates to:
  /// **'Someone changed this entry while you were editing.'**
  String get bibleStale;

  /// No description provided for @rulesHint.
  ///
  /// In en, this message translates to:
  /// **'Facts about the world that every scene must respect.'**
  String get rulesHint;

  /// No description provided for @arcsHint.
  ///
  /// In en, this message translates to:
  /// **'The through-lines of the story.'**
  String get arcsHint;

  /// No description provided for @listAddLine.
  ///
  /// In en, this message translates to:
  /// **'Add a line'**
  String get listAddLine;

  /// No description provided for @listRemoveLine.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get listRemoveLine;

  /// No description provided for @listEmptyLine.
  ///
  /// In en, this message translates to:
  /// **'Write something or remove the line.'**
  String get listEmptyLine;

  /// No description provided for @listFull.
  ///
  /// In en, this message translates to:
  /// **'At most {max} lines.'**
  String listFull(int max);

  /// No description provided for @bibleThreads.
  ///
  /// In en, this message translates to:
  /// **'Plot threads'**
  String get bibleThreads;

  /// No description provided for @bibleForeshadowing.
  ///
  /// In en, this message translates to:
  /// **'Foreshadowing'**
  String get bibleForeshadowing;

  /// No description provided for @threadsHint.
  ///
  /// In en, this message translates to:
  /// **'Questions and lines of action the story has opened and must close.'**
  String get threadsHint;

  /// No description provided for @foreshadowHint.
  ///
  /// In en, this message translates to:
  /// **'Things planted early that the story must pay off.'**
  String get foreshadowHint;

  /// No description provided for @storyOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get storyOpen;

  /// No description provided for @storyResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get storyResolved;

  /// No description provided for @storyAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get storyAll;

  /// No description provided for @storyNewThread.
  ///
  /// In en, this message translates to:
  /// **'New plot thread'**
  String get storyNewThread;

  /// No description provided for @storyNewForeshadow.
  ///
  /// In en, this message translates to:
  /// **'New foreshadowing'**
  String get storyNewForeshadow;

  /// No description provided for @storyTextLabel.
  ///
  /// In en, this message translates to:
  /// **'What it is'**
  String get storyTextLabel;

  /// No description provided for @storyOpensLabel.
  ///
  /// In en, this message translates to:
  /// **'Opened in scene (empty: from the start)'**
  String get storyOpensLabel;

  /// No description provided for @storyFromStart.
  ///
  /// In en, this message translates to:
  /// **'From the start'**
  String get storyFromStart;

  /// No description provided for @storyOpenedIn.
  ///
  /// In en, this message translates to:
  /// **'Opened in scene {scene}'**
  String storyOpenedIn(int scene);

  /// No description provided for @storyResolvedIn.
  ///
  /// In en, this message translates to:
  /// **'Resolved in scene {scene}'**
  String storyResolvedIn(int scene);

  /// No description provided for @storyResolve.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get storyResolve;

  /// No description provided for @storyResolveTitle.
  ///
  /// In en, this message translates to:
  /// **'Which scene resolves it?'**
  String get storyResolveTitle;

  /// No description provided for @storyResolveLabel.
  ///
  /// In en, this message translates to:
  /// **'Scene number'**
  String get storyResolveLabel;

  /// No description provided for @storySceneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a scene number of {min} or more.'**
  String storySceneNumber(int min);

  /// No description provided for @storyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get storyDeleteTitle;

  /// No description provided for @storyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Use this for a mistake. To say the story has dealt with it, resolve it instead.'**
  String get storyDeleteBody;

  /// No description provided for @tabCanon.
  ///
  /// In en, this message translates to:
  /// **'Canon'**
  String get tabCanon;

  /// No description provided for @canonHint.
  ///
  /// In en, this message translates to:
  /// **'Everything the story has established: what was read from the prose and what you stated.'**
  String get canonHint;

  /// No description provided for @canonSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Words in the fact'**
  String get canonSearchLabel;

  /// No description provided for @canonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get canonSearch;

  /// No description provided for @canonAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get canonAbout;

  /// No description provided for @canonAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get canonAny;

  /// No description provided for @canonKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get canonKind;

  /// No description provided for @canonStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get canonStatus;

  /// No description provided for @canonOrigin.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get canonOrigin;

  /// No description provided for @canonAsOf.
  ///
  /// In en, this message translates to:
  /// **'Holds at scene'**
  String get canonAsOf;

  /// No description provided for @kindFact.
  ///
  /// In en, this message translates to:
  /// **'Fact'**
  String get kindFact;

  /// No description provided for @kindBelief.
  ///
  /// In en, this message translates to:
  /// **'Belief'**
  String get kindBelief;

  /// No description provided for @kindPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get kindPlan;

  /// No description provided for @kindRule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get kindRule;

  /// No description provided for @kindForeshadow.
  ///
  /// In en, this message translates to:
  /// **'Foreshadowing'**
  String get kindForeshadow;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusStale.
  ///
  /// In en, this message translates to:
  /// **'Needs checking'**
  String get statusStale;

  /// No description provided for @statusRetracted.
  ///
  /// In en, this message translates to:
  /// **'Retracted'**
  String get statusRetracted;

  /// No description provided for @originExtracted.
  ///
  /// In en, this message translates to:
  /// **'Read from the prose'**
  String get originExtracted;

  /// No description provided for @originAuthor.
  ///
  /// In en, this message translates to:
  /// **'Stated by the author'**
  String get originAuthor;

  /// No description provided for @canonFrom.
  ///
  /// In en, this message translates to:
  /// **'From the start'**
  String get canonFrom;

  /// No description provided for @canonFromScene.
  ///
  /// In en, this message translates to:
  /// **'From scene {from}'**
  String canonFromScene(int from);

  /// No description provided for @canonUntil.
  ///
  /// In en, this message translates to:
  /// **'until scene {to}'**
  String canonUntil(int to);

  /// No description provided for @canonKnownTo.
  ///
  /// In en, this message translates to:
  /// **'Known to: {names}'**
  String canonKnownTo(String names);

  /// No description provided for @canonDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get canonDetails;

  /// No description provided for @canonEvidence.
  ///
  /// In en, this message translates to:
  /// **'Read from'**
  String get canonEvidence;

  /// No description provided for @canonNoEvidence.
  ///
  /// In en, this message translates to:
  /// **'No prose is cited for this fact.'**
  String get canonNoEvidence;

  /// No description provided for @canonEvidenceScene.
  ///
  /// In en, this message translates to:
  /// **'Scene {scene}'**
  String canonEvidenceScene(int scene);

  /// No description provided for @canonEvidenceGone.
  ///
  /// In en, this message translates to:
  /// **'The cited text is not available.'**
  String get canonEvidenceGone;

  /// No description provided for @canonState.
  ///
  /// In en, this message translates to:
  /// **'State a fact'**
  String get canonState;

  /// No description provided for @canonPredicate.
  ///
  /// In en, this message translates to:
  /// **'What is said (like located_at)'**
  String get canonPredicate;

  /// No description provided for @canonPredicateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use lower-case English letters, digits and _, starting with a letter.'**
  String get canonPredicateInvalid;

  /// No description provided for @canonObjectEntity.
  ///
  /// In en, this message translates to:
  /// **'Points to an entry'**
  String get canonObjectEntity;

  /// No description provided for @canonObjectValue.
  ///
  /// In en, this message translates to:
  /// **'A value'**
  String get canonObjectValue;

  /// No description provided for @canonValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get canonValueLabel;

  /// No description provided for @canonEntryLabel.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get canonEntryLabel;

  /// No description provided for @canonFromLabel.
  ///
  /// In en, this message translates to:
  /// **'Holds from scene (empty: the start)'**
  String get canonFromLabel;

  /// No description provided for @canonUntilLabel.
  ///
  /// In en, this message translates to:
  /// **'Holds until scene (empty: still holds)'**
  String get canonUntilLabel;

  /// No description provided for @canonKnownLabel.
  ///
  /// In en, this message translates to:
  /// **'Who knows it'**
  String get canonKnownLabel;

  /// No description provided for @canonEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get canonEveryone;

  /// No description provided for @canonChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose one'**
  String get canonChoose;

  /// No description provided for @canonNoEntities.
  ///
  /// In en, this message translates to:
  /// **'Add characters or places to the story bible first.'**
  String get canonNoEntities;

  /// No description provided for @canonClose.
  ///
  /// In en, this message translates to:
  /// **'Stops holding…'**
  String get canonClose;

  /// No description provided for @canonCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'From which scene does it no longer hold?'**
  String get canonCloseTitle;

  /// No description provided for @canonRetract.
  ///
  /// In en, this message translates to:
  /// **'Retract'**
  String get canonRetract;

  /// No description provided for @canonRetractTitle.
  ///
  /// In en, this message translates to:
  /// **'Retract this fact?'**
  String get canonRetractTitle;

  /// No description provided for @canonRetractBody.
  ///
  /// In en, this message translates to:
  /// **'It will no longer be relied on. Use this for a fact that was never true.'**
  String get canonRetractBody;

  /// No description provided for @errCanonUnknownEntity.
  ///
  /// In en, this message translates to:
  /// **'An entry named here no longer exists.'**
  String get errCanonUnknownEntity;

  /// No description provided for @errCanonClose.
  ///
  /// In en, this message translates to:
  /// **'This fact cannot be changed that way; it may already be closed or retracted.'**
  String get errCanonClose;

  /// No description provided for @tabReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get tabReview;

  /// No description provided for @impactTitle.
  ///
  /// In en, this message translates to:
  /// **'Scenes an edit may have left behind'**
  String get impactTitle;

  /// No description provided for @impactHint.
  ///
  /// In en, this message translates to:
  /// **'When you change a scene, later scenes that relied on the old facts are listed here.'**
  String get impactHint;

  /// No description provided for @impactNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs review.'**
  String get impactNone;

  /// No description provided for @impactChanged.
  ///
  /// In en, this message translates to:
  /// **'{name}: “{predicate}” changed'**
  String impactChanged(String name, String predicate);

  /// No description provided for @impactMentions.
  ///
  /// In en, this message translates to:
  /// **'Mentions {name}, who changed'**
  String impactMentions(String name);

  /// No description provided for @impactDeletedEntry.
  ///
  /// In en, this message translates to:
  /// **'a removed entry'**
  String get impactDeletedEntry;

  /// No description provided for @impactCause.
  ///
  /// In en, this message translates to:
  /// **'Caused by the edit of scene {scene}'**
  String impactCause(int scene);

  /// No description provided for @impactFine.
  ///
  /// In en, this message translates to:
  /// **'It is fine as it is'**
  String get impactFine;

  /// No description provided for @impactOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the scene'**
  String get impactOpen;

  /// No description provided for @repairPropose.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Propose a repair for 1 scene} other{Propose repairs for {count} scenes}}'**
  String repairPropose(int count);

  /// No description provided for @repairProposeHint.
  ///
  /// In en, this message translates to:
  /// **'A job writes a proposed new version of each chosen scene. Nothing changes until you approve it.'**
  String get repairProposeHint;

  /// No description provided for @repairsTitle.
  ///
  /// In en, this message translates to:
  /// **'Proposed repairs'**
  String get repairsTitle;

  /// No description provided for @repairsNone.
  ///
  /// In en, this message translates to:
  /// **'No proposed repairs.'**
  String get repairsNone;

  /// No description provided for @repairsShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show decided ones too'**
  String get repairsShowAll;

  /// No description provided for @repairScene.
  ///
  /// In en, this message translates to:
  /// **'Scene {scene}'**
  String repairScene(int scene);

  /// No description provided for @repairUnresolved.
  ///
  /// In en, this message translates to:
  /// **'{count} problems still seen'**
  String repairUnresolved(int count);

  /// No description provided for @repairClean.
  ///
  /// In en, this message translates to:
  /// **'No problems seen'**
  String get repairClean;

  /// No description provided for @repairProposed.
  ///
  /// In en, this message translates to:
  /// **'Proposed'**
  String get repairProposed;

  /// No description provided for @repairApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get repairApproved;

  /// No description provided for @repairRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get repairRejected;

  /// No description provided for @repairSuperseded.
  ///
  /// In en, this message translates to:
  /// **'Replaced'**
  String get repairSuperseded;

  /// No description provided for @repairReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get repairReview;

  /// No description provided for @repairApprove.
  ///
  /// In en, this message translates to:
  /// **'Publish this version'**
  String get repairApprove;

  /// No description provided for @repairReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get repairReject;

  /// No description provided for @repairFullText.
  ///
  /// In en, this message translates to:
  /// **'Show the whole proposed text'**
  String get repairFullText;

  /// No description provided for @repairChanges.
  ///
  /// In en, this message translates to:
  /// **'Show the changes'**
  String get repairChanges;

  /// No description provided for @errRepairNotProposed.
  ///
  /// In en, this message translates to:
  /// **'This repair was already decided.'**
  String get errRepairNotProposed;

  /// No description provided for @errRepairStale.
  ///
  /// In en, this message translates to:
  /// **'The scene changed after this repair was written, so it cannot be published.'**
  String get errRepairStale;

  /// No description provided for @tabBranches.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get tabBranches;

  /// No description provided for @branchesHint.
  ///
  /// In en, this message translates to:
  /// **'A branch is another version of the story from a chosen point. The main line stays as it is.'**
  String get branchesHint;

  /// No description provided for @branchMain.
  ///
  /// In en, this message translates to:
  /// **'main line'**
  String get branchMain;

  /// No description provided for @branchFrom.
  ///
  /// In en, this message translates to:
  /// **'Forked from {parent}'**
  String branchFrom(String parent);

  /// No description provided for @branchShares.
  ///
  /// In en, this message translates to:
  /// **'Shares the scenes up to {scene}'**
  String branchShares(int scene);

  /// No description provided for @branchSharesAll.
  ///
  /// In en, this message translates to:
  /// **'Started with all the scenes'**
  String get branchSharesAll;

  /// No description provided for @branchScenes.
  ///
  /// In en, this message translates to:
  /// **'{count} scenes with prose'**
  String branchScenes(int count);

  /// No description provided for @branchCurrent.
  ///
  /// In en, this message translates to:
  /// **'Working here'**
  String get branchCurrent;

  /// No description provided for @branchSwitch.
  ///
  /// In en, this message translates to:
  /// **'Work on this'**
  String get branchSwitch;

  /// No description provided for @branchFork.
  ///
  /// In en, this message translates to:
  /// **'New branch'**
  String get branchFork;

  /// No description provided for @branchNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (letters, digits, . _ -)'**
  String get branchNameLabel;

  /// No description provided for @branchNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Start with a letter or digit; use letters, digits, . _ - (up to 64).'**
  String get branchNameInvalid;

  /// No description provided for @branchFromLabel.
  ///
  /// In en, this message translates to:
  /// **'Fork from'**
  String get branchFromLabel;

  /// No description provided for @branchAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Keep scenes up to number (empty: all; 0: none)'**
  String get branchAtLabel;

  /// No description provided for @errBranchName.
  ///
  /// In en, this message translates to:
  /// **'A branch with this name already exists.'**
  String get errBranchName;

  /// No description provided for @branchOn.
  ///
  /// In en, this message translates to:
  /// **'You are working on the branch “{name}”.'**
  String branchOn(String name);

  /// No description provided for @branchBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the main line'**
  String get branchBack;

  /// No description provided for @compareTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare a scene across branches'**
  String get compareTitle;

  /// No description provided for @compareScene.
  ///
  /// In en, this message translates to:
  /// **'Scene number'**
  String get compareScene;

  /// No description provided for @compareLeft.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get compareLeft;

  /// No description provided for @compareRight.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get compareRight;

  /// No description provided for @compareRun.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compareRun;

  /// No description provided for @compareNoScene.
  ///
  /// In en, this message translates to:
  /// **'There is no scene with that number.'**
  String get compareNoScene;

  /// No description provided for @compareSame.
  ///
  /// In en, this message translates to:
  /// **'Both say the same.'**
  String get compareSame;

  /// No description provided for @tabExports.
  ///
  /// In en, this message translates to:
  /// **'Exports'**
  String get tabExports;

  /// No description provided for @exportsHint.
  ///
  /// In en, this message translates to:
  /// **'The whole manuscript as one file. Exports expire after a while; make a new one when one does.'**
  String get exportsHint;

  /// No description provided for @exportMake.
  ///
  /// In en, this message translates to:
  /// **'Make an export'**
  String get exportMake;

  /// No description provided for @exportFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get exportFormat;

  /// No description provided for @exportsNone.
  ///
  /// In en, this message translates to:
  /// **'No exports yet.'**
  String get exportsNone;

  /// No description provided for @exportDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get exportDownload;

  /// No description provided for @exportDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get exportDownloading;

  /// No description provided for @exportSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}.'**
  String exportSaved(String name);

  /// No description provided for @exportExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get exportExpired;

  /// No description provided for @exportExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {when}'**
  String exportExpires(String when);

  /// No description provided for @exportDetails.
  ///
  /// In en, this message translates to:
  /// **'{words} words · {size}'**
  String exportDetails(String words, String size);

  /// No description provided for @exportSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be saved.'**
  String get exportSaveFailed;

  /// No description provided for @exportsGo.
  ///
  /// In en, this message translates to:
  /// **'Go to exports'**
  String get exportsGo;

  /// No description provided for @tokenNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Your token could not be saved on this device, so you will need to sign in again next time.'**
  String get tokenNotSaved;

  /// No description provided for @adminProviders.
  ///
  /// In en, this message translates to:
  /// **'Providers'**
  String get adminProviders;

  /// No description provided for @providersHint.
  ///
  /// In en, this message translates to:
  /// **'A provider connection is where models are called and the key that signs in. Models are set up on the Models page and refer to a connection.'**
  String get providersHint;

  /// No description provided for @secretStoreOff.
  ///
  /// In en, this message translates to:
  /// **'This server has no secret key set (NOVELIST_SECRET_KEY), so it cannot keep provider keys. Set it and restart the server.'**
  String get secretStoreOff;

  /// No description provided for @secretStoreUnreadable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stored key cannot be read: the server\'s secret key changed. Enter it again.} other{{count} stored keys cannot be read: the server\'s secret key changed. Enter them again.}}'**
  String secretStoreUnreadable(int count);

  /// No description provided for @providerNew.
  ///
  /// In en, this message translates to:
  /// **'New provider'**
  String get providerNew;

  /// No description provided for @providerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get providerEdit;

  /// No description provided for @providerSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get providerSave;

  /// No description provided for @providerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get providerName;

  /// No description provided for @providerKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get providerKind;

  /// No description provided for @providerUrl.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get providerUrl;

  /// No description provided for @providerUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://… (http only for this computer)'**
  String get providerUrlHint;

  /// No description provided for @providerUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use an https:// address; http works only for localhost.'**
  String get providerUrlInvalid;

  /// No description provided for @providerUrlNeeded.
  ///
  /// In en, this message translates to:
  /// **'This kind of connection needs an address.'**
  String get providerUrlNeeded;

  /// No description provided for @providerKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get providerKey;

  /// No description provided for @providerKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Kept sealed on the server. It is never shown again.'**
  String get providerKeyHint;

  /// No description provided for @providerKeyStored.
  ///
  /// In en, this message translates to:
  /// **'A key is stored'**
  String get providerKeyStored;

  /// No description provided for @providerKeyNone.
  ///
  /// In en, this message translates to:
  /// **'No key'**
  String get providerKeyNone;

  /// No description provided for @providerKeyUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The stored key cannot be read'**
  String get providerKeyUnreadable;

  /// No description provided for @providerSetKey.
  ///
  /// In en, this message translates to:
  /// **'Set key'**
  String get providerSetKey;

  /// No description provided for @providerReplaceKey.
  ///
  /// In en, this message translates to:
  /// **'Replace key'**
  String get providerReplaceKey;

  /// No description provided for @providerClearKey.
  ///
  /// In en, this message translates to:
  /// **'Remove key'**
  String get providerClearKey;

  /// No description provided for @providerDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get providerDelete;

  /// No description provided for @providerDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”? Its stored key is removed too.'**
  String providerDeleteConfirm(String name);

  /// No description provided for @providersNone.
  ///
  /// In en, this message translates to:
  /// **'No providers yet.'**
  String get providersNone;

  /// No description provided for @kindAnthropic.
  ///
  /// In en, this message translates to:
  /// **'Anthropic'**
  String get kindAnthropic;

  /// No description provided for @kindGemini.
  ///
  /// In en, this message translates to:
  /// **'Google Gemini'**
  String get kindGemini;

  /// No description provided for @kindOpenai.
  ///
  /// In en, this message translates to:
  /// **'OpenAI-compatible'**
  String get kindOpenai;

  /// No description provided for @kindOllama.
  ///
  /// In en, this message translates to:
  /// **'Ollama (this network)'**
  String get kindOllama;

  /// No description provided for @errProviderInUse.
  ///
  /// In en, this message translates to:
  /// **'The saved model configuration still uses this connection. Change the configuration first.'**
  String get errProviderInUse;

  /// No description provided for @errProviderName.
  ///
  /// In en, this message translates to:
  /// **'A provider with this name exists.'**
  String get errProviderName;

  /// No description provided for @errSecretStore.
  ///
  /// In en, this message translates to:
  /// **'This server has no secret key, so a key cannot be stored.'**
  String get errSecretStore;

  /// No description provided for @navAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get navAdmin;

  /// No description provided for @adminAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get adminAccess;

  /// No description provided for @adminOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Administration needs an owner token.'**
  String get adminOwnerOnly;

  /// No description provided for @accessHint.
  ///
  /// In en, this message translates to:
  /// **'Tokens decide who can use this server and which novels they reach. A token\'s secret is shown once, when it is made.'**
  String get accessHint;

  /// No description provided for @tokenNew.
  ///
  /// In en, this message translates to:
  /// **'New token'**
  String get tokenNew;

  /// No description provided for @tokenPair.
  ///
  /// In en, this message translates to:
  /// **'Pair a device'**
  String get tokenPair;

  /// No description provided for @tokenName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get tokenName;

  /// No description provided for @tokenNameHint.
  ///
  /// In en, this message translates to:
  /// **'What it is for, for example “phone”'**
  String get tokenNameHint;

  /// No description provided for @tokenRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get tokenRole;

  /// No description provided for @tokenExpiry.
  ///
  /// In en, this message translates to:
  /// **'Stops working after this many days (empty: never)'**
  String get tokenExpiry;

  /// No description provided for @tokenExpiryInvalid.
  ///
  /// In en, this message translates to:
  /// **'A whole number of days from 1 to 3650.'**
  String get tokenExpiryInvalid;

  /// No description provided for @tokenNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give it a name.'**
  String get tokenNameRequired;

  /// No description provided for @tokenAdultOption.
  ///
  /// In en, this message translates to:
  /// **'May see and write explicit novels'**
  String get tokenAdultOption;

  /// No description provided for @tokenRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get tokenRevoked;

  /// No description provided for @tokenThis.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get tokenThis;

  /// No description provided for @tokenExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {when}'**
  String tokenExpires(String when);

  /// No description provided for @tokenNoExpiry.
  ///
  /// In en, this message translates to:
  /// **'Does not expire'**
  String get tokenNoExpiry;

  /// No description provided for @tokenReaches.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Reaches no novel} =1{Reaches 1 novel} other{Reaches {count} novels}}'**
  String tokenReaches(int count);

  /// No description provided for @tokenReachesAll.
  ///
  /// In en, this message translates to:
  /// **'Reaches every novel'**
  String get tokenReachesAll;

  /// No description provided for @tokenRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get tokenRevoke;

  /// No description provided for @tokenRevokeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Revoke “{name}”? It stops working at once and cannot be turned back on.'**
  String tokenRevokeConfirm(String name);

  /// No description provided for @tokenSecretTitle.
  ///
  /// In en, this message translates to:
  /// **'Copy the token now'**
  String get tokenSecretTitle;

  /// No description provided for @tokenSecretHint.
  ///
  /// In en, this message translates to:
  /// **'This is the only time it is shown. Keep it somewhere safe: anyone who has it has this access.'**
  String get tokenSecretHint;

  /// No description provided for @tokenCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get tokenCopy;

  /// No description provided for @tokenCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get tokenCopied;

  /// No description provided for @pairTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair a device'**
  String get pairTitle;

  /// No description provided for @pairHint.
  ///
  /// In en, this message translates to:
  /// **'A code that works once, within ten minutes. On the other device, sign in with a pairing code.'**
  String get pairHint;

  /// No description provided for @pairCode.
  ///
  /// In en, this message translates to:
  /// **'Pairing code'**
  String get pairCode;

  /// No description provided for @pairQr.
  ///
  /// In en, this message translates to:
  /// **'The link for a QR code: the server and the code'**
  String get pairQr;

  /// No description provided for @pairExpires.
  ///
  /// In en, this message translates to:
  /// **'Works once, until {when}.'**
  String pairExpires(String when);

  /// No description provided for @grantsTitle.
  ///
  /// In en, this message translates to:
  /// **'Access to novels'**
  String get grantsTitle;

  /// No description provided for @grantsOpen.
  ///
  /// In en, this message translates to:
  /// **'Novels'**
  String get grantsOpen;

  /// No description provided for @grantsNone.
  ///
  /// In en, this message translates to:
  /// **'None: this token reaches no novel.'**
  String get grantsNone;

  /// No description provided for @grantsAll.
  ///
  /// In en, this message translates to:
  /// **'An owner token reaches every novel.'**
  String get grantsAll;

  /// No description provided for @grantAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get grantAdd;

  /// No description provided for @grantRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get grantRemove;

  /// No description provided for @grantNovel.
  ///
  /// In en, this message translates to:
  /// **'Novel'**
  String get grantNovel;

  /// No description provided for @tokenAdultAllowed.
  ///
  /// In en, this message translates to:
  /// **'Explicit novels allowed'**
  String get tokenAdultAllowed;

  /// No description provided for @tokenAdultNot.
  ///
  /// In en, this message translates to:
  /// **'Explicit novels not allowed'**
  String get tokenAdultNot;

  /// No description provided for @tokensNone.
  ///
  /// In en, this message translates to:
  /// **'No tokens.'**
  String get tokensNone;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get adminTitle;

  /// No description provided for @adminAudit.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get adminAudit;

  /// No description provided for @auditHint.
  ///
  /// In en, this message translates to:
  /// **'Who changed the server\'s configuration, and which fields. Values and keys are never recorded.'**
  String get auditHint;

  /// No description provided for @auditNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been changed yet.'**
  String get auditNone;

  /// No description provided for @auditBy.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String auditBy(String name);

  /// No description provided for @adminStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get adminStatus;

  /// No description provided for @statusHint.
  ///
  /// In en, this message translates to:
  /// **'Whether the worker that runs jobs is there, how many jobs wait, and whether any model is set up.'**
  String get statusHint;

  /// No description provided for @statusRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get statusRefresh;

  /// No description provided for @statusWorkers.
  ///
  /// In en, this message translates to:
  /// **'Workers'**
  String get statusWorkers;

  /// No description provided for @statusNoWorkers.
  ///
  /// In en, this message translates to:
  /// **'No worker has reported in the last {seconds} seconds, so a started job waits.'**
  String statusNoWorkers(int seconds);

  /// No description provided for @statusWorkerLine.
  ///
  /// In en, this message translates to:
  /// **'{id}: version {version}, last seen {when}'**
  String statusWorkerLine(String id, String version, String when);

  /// No description provided for @statusQueue.
  ///
  /// In en, this message translates to:
  /// **'{queued} waiting, {running} running'**
  String statusQueue(int queued, int running);

  /// No description provided for @statusModels.
  ///
  /// In en, this message translates to:
  /// **'Model setup'**
  String get statusModels;

  /// No description provided for @statusModelsOk.
  ///
  /// In en, this message translates to:
  /// **'At least one tier is configured.'**
  String get statusModelsOk;

  /// No description provided for @statusModelsNone.
  ///
  /// In en, this message translates to:
  /// **'No tier is configured, so a job would fail.'**
  String get statusModelsNone;

  /// No description provided for @statusModelsUnknown.
  ///
  /// In en, this message translates to:
  /// **'This server cannot say.'**
  String get statusModelsUnknown;

  /// No description provided for @statusConfigVersion.
  ///
  /// In en, this message translates to:
  /// **'Configuration version {version}'**
  String statusConfigVersion(int version);

  /// No description provided for @bannerNoWorker.
  ///
  /// In en, this message translates to:
  /// **'No worker is running, so jobs you start will wait.'**
  String get bannerNoWorker;

  /// No description provided for @bannerNoModels.
  ///
  /// In en, this message translates to:
  /// **'No model is configured, so jobs would fail.'**
  String get bannerNoModels;

  /// No description provided for @bannerStatus.
  ///
  /// In en, this message translates to:
  /// **'Open status'**
  String get bannerStatus;

  /// No description provided for @bannerModels.
  ///
  /// In en, this message translates to:
  /// **'Set up models'**
  String get bannerModels;

  /// No description provided for @adminModels.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get adminModels;

  /// No description provided for @adminLimits.
  ///
  /// In en, this message translates to:
  /// **'Limits'**
  String get adminLimits;

  /// No description provided for @modelsHint.
  ///
  /// In en, this message translates to:
  /// **'A tier is a list of models tried in order: the first is used and the rest are fallbacks. Roles use premium and economy by default; a novel can pick others.'**
  String get modelsHint;

  /// No description provided for @modelsSourceDatabase.
  ///
  /// In en, this message translates to:
  /// **'Saved on this server. The worker uses it for every job that starts from now on.'**
  String get modelsSourceDatabase;

  /// No description provided for @modelsSourceFile.
  ///
  /// In en, this message translates to:
  /// **'Read from the server\'s models file. Saving here takes over from the file.'**
  String get modelsSourceFile;

  /// No description provided for @modelsSourceNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing is configured yet, so no job can run a model.'**
  String get modelsSourceNone;

  /// No description provided for @modelsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get modelsSave;

  /// No description provided for @modelsCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get modelsCheck;

  /// No description provided for @modelsDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get modelsDiscard;

  /// No description provided for @modelsUseFile.
  ///
  /// In en, this message translates to:
  /// **'Use the models file again'**
  String get modelsUseFile;

  /// No description provided for @modelsUseFileConfirm.
  ///
  /// In en, this message translates to:
  /// **'Forget the configuration saved on the server and use the models file again?'**
  String get modelsUseFileConfirm;

  /// No description provided for @modelsImport.
  ///
  /// In en, this message translates to:
  /// **'Import the models file'**
  String get modelsImport;

  /// No description provided for @modelsUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get modelsUnsaved;

  /// No description provided for @modelsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. Jobs that start from now on use it.'**
  String get modelsSaved;

  /// No description provided for @modelsImported.
  ///
  /// In en, this message translates to:
  /// **'Imported: {created} new and {reused} existing connections, {keys} keys stored.'**
  String modelsImported(int created, int reused, int keys);

  /// No description provided for @tierEmpty.
  ///
  /// In en, this message translates to:
  /// **'No model: this tier is not configured.'**
  String get tierEmpty;

  /// No description provided for @entryProvider.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get entryProvider;

  /// No description provided for @entryModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get entryModel;

  /// No description provided for @entryPriceRef.
  ///
  /// In en, this message translates to:
  /// **'Price reference'**
  String get entryPriceRef;

  /// No description provided for @entryPriceRefHint.
  ///
  /// In en, this message translates to:
  /// **'provider:model in the price catalogue'**
  String get entryPriceRefHint;

  /// No description provided for @entryRateIn.
  ///
  /// In en, this message translates to:
  /// **'Input, USD per million tokens'**
  String get entryRateIn;

  /// No description provided for @entryRateOut.
  ///
  /// In en, this message translates to:
  /// **'Output, USD per million tokens'**
  String get entryRateOut;

  /// No description provided for @entryPriceNote.
  ///
  /// In en, this message translates to:
  /// **'Give a price reference, or both rates, unless the catalogue knows the model by this name.'**
  String get entryPriceNote;

  /// No description provided for @entryUncensored.
  ///
  /// In en, this message translates to:
  /// **'Allowed to write explicit fiction (your statement)'**
  String get entryUncensored;

  /// No description provided for @entryPrompted.
  ///
  /// In en, this message translates to:
  /// **'The model ignores tool calls: ask for JSON in the prompt'**
  String get entryPrompted;

  /// No description provided for @entryUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get entryUp;

  /// No description provided for @entryDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get entryDown;

  /// No description provided for @entryRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get entryRemove;

  /// No description provided for @entryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a model'**
  String get entryAdd;

  /// No description provided for @entryFirst.
  ///
  /// In en, this message translates to:
  /// **'Tried first'**
  String get entryFirst;

  /// No description provided for @entryFallback.
  ///
  /// In en, this message translates to:
  /// **'Fallback {n}'**
  String entryFallback(int n);

  /// No description provided for @errModelName.
  ///
  /// In en, this message translates to:
  /// **'A name without spaces, up to 200 characters.'**
  String get errModelName;

  /// No description provided for @errPriceRef.
  ///
  /// In en, this message translates to:
  /// **'Write it as provider:model, without spaces.'**
  String get errPriceRef;

  /// No description provided for @errRate.
  ///
  /// In en, this message translates to:
  /// **'An amount such as 1.5, under 1,000,000, with at most six decimals.'**
  String get errRate;

  /// No description provided for @errBothRates.
  ///
  /// In en, this message translates to:
  /// **'Give both rates, or neither.'**
  String get errBothRates;

  /// No description provided for @errPickConnection.
  ///
  /// In en, this message translates to:
  /// **'Pick a connection.'**
  String get errPickConnection;

  /// No description provided for @embeddingTitle.
  ///
  /// In en, this message translates to:
  /// **'Embedding model'**
  String get embeddingTitle;

  /// No description provided for @embeddingHint.
  ///
  /// In en, this message translates to:
  /// **'Used to find passages by meaning. The database column is 1024 wide, so the model must produce exactly 1024 numbers. Without one, novels run without vector recall.'**
  String get embeddingHint;

  /// No description provided for @embeddingUncensored.
  ///
  /// In en, this message translates to:
  /// **'Explicit novels may use it for recall'**
  String get embeddingUncensored;

  /// No description provided for @embeddingAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an embedding model'**
  String get embeddingAdd;

  /// No description provided for @embeddingRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove it'**
  String get embeddingRemove;

  /// No description provided for @classifierTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety classifier'**
  String get classifierTitle;

  /// No description provided for @classifierHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. A model that reads the text before it is kept. It reads what the writer wrote, so it must be allowed to read explicit fiction.'**
  String get classifierHint;

  /// No description provided for @classifierAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a classifier'**
  String get classifierAdd;

  /// No description provided for @findingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Findings'**
  String get findingsTitle;

  /// No description provided for @findingsNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to report.'**
  String get findingsNone;

  /// No description provided for @findingsBlocked.
  ///
  /// In en, this message translates to:
  /// **'It cannot be saved until the errors are fixed.'**
  String get findingsBlocked;

  /// No description provided for @sevError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get sevError;

  /// No description provided for @sevWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get sevWarning;

  /// No description provided for @sevInfo.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get sevInfo;

  /// No description provided for @systemHint.
  ///
  /// In en, this message translates to:
  /// **'Limits the API applies to every caller. A change applies at once and again whenever the server starts.'**
  String get systemHint;

  /// No description provided for @systemRate.
  ///
  /// In en, this message translates to:
  /// **'Requests a minute for one caller (0: no limit)'**
  String get systemRate;

  /// No description provided for @systemAuth.
  ///
  /// In en, this message translates to:
  /// **'Failed sign-ins a minute for one address (0: no limit)'**
  String get systemAuth;

  /// No description provided for @systemSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. It applies now.'**
  String get systemSaved;

  /// No description provided for @errLimit.
  ///
  /// In en, this message translates to:
  /// **'A whole number from 0 to 1,000,000.'**
  String get errLimit;

  /// No description provided for @errConfigInvalid.
  ///
  /// In en, this message translates to:
  /// **'The configuration cannot work, so it was not saved. See the findings.'**
  String get errConfigInvalid;

  /// No description provided for @errConfigExists.
  ///
  /// In en, this message translates to:
  /// **'A configuration is saved already.'**
  String get errConfigExists;

  /// No description provided for @errNoModelsFile.
  ///
  /// In en, this message translates to:
  /// **'This server has no models file to import.'**
  String get errNoModelsFile;

  /// No description provided for @errBatch.
  ///
  /// In en, this message translates to:
  /// **'A number above 0 and at most 1, such as 0.5.'**
  String get errBatch;

  /// No description provided for @errDimension.
  ///
  /// In en, this message translates to:
  /// **'A whole number from 1 to 65536.'**
  String get errDimension;

  /// No description provided for @entryAdvanced.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get entryAdvanced;

  /// No description provided for @entryBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch price share (1: the same price)'**
  String get entryBatch;

  /// No description provided for @entryReasoning.
  ///
  /// In en, this message translates to:
  /// **'Does the output count already include thinking?'**
  String get entryReasoning;

  /// No description provided for @reasonUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not known (thinking is added)'**
  String get reasonUnknown;

  /// No description provided for @reasonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get reasonYes;

  /// No description provided for @reasonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get reasonNo;

  /// No description provided for @embeddingWidth.
  ///
  /// In en, this message translates to:
  /// **'Width (numbers per passage)'**
  String get embeddingWidth;

  /// No description provided for @adultConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'This part of the app is for adults'**
  String get adultConfirmTitle;

  /// No description provided for @adultConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Novels rated explicit contain sexually explicit fiction. Continue only if you are 18 or older and it is legal where you are.'**
  String get adultConfirmBody;

  /// No description provided for @adultConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'I am 18 or older'**
  String get adultConfirmYes;

  /// No description provided for @adultBadge.
  ///
  /// In en, this message translates to:
  /// **'18+'**
  String get adultBadge;

  /// No description provided for @adultHideLabel.
  ///
  /// In en, this message translates to:
  /// **'Hide explicit novels in the library'**
  String get adultHideLabel;

  /// No description provided for @adultHideNote.
  ///
  /// In en, this message translates to:
  /// **'They stay on the server and open from their address; they are only left out of the list on this device.'**
  String get adultHideNote;

  /// No description provided for @adultSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Explicit fiction'**
  String get adultSettingsTitle;

  /// No description provided for @contentTitle.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get contentTitle;

  /// No description provided for @contentRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get contentRating;

  /// No description provided for @contentGenre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get contentGenre;

  /// No description provided for @contentForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get contentForm;

  /// No description provided for @contentLanes.
  ///
  /// In en, this message translates to:
  /// **'Themes you allow'**
  String get contentLanes;

  /// No description provided for @contentLanesNote.
  ///
  /// In en, this message translates to:
  /// **'Every theme is off unless you choose it, and a chosen one is allowed, never required. The ones you leave out are told to the writer as forbidden.'**
  String get contentLanesNote;

  /// No description provided for @contentDialect.
  ///
  /// In en, this message translates to:
  /// **'Dialect'**
  String get contentDialect;

  /// No description provided for @contentDialogue.
  ///
  /// In en, this message translates to:
  /// **'Dialogue'**
  String get contentDialogue;

  /// No description provided for @contentMinAge.
  ///
  /// In en, this message translates to:
  /// **'Youngest age a character may have'**
  String get contentMinAge;

  /// No description provided for @contentMinAgeNote.
  ///
  /// In en, this message translates to:
  /// **'18 or more. It can only be raised later.'**
  String get contentMinAgeNote;

  /// No description provided for @contentWords.
  ///
  /// In en, this message translates to:
  /// **'Words per chapter (optional)'**
  String get contentWords;

  /// No description provided for @contentWordsLow.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get contentWordsLow;

  /// No description provided for @contentWordsHigh.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get contentWordsHigh;

  /// No description provided for @errMinAge.
  ///
  /// In en, this message translates to:
  /// **'A whole number from 18 to 99.'**
  String get errMinAge;

  /// No description provided for @errWords.
  ///
  /// In en, this message translates to:
  /// **'Give both, each a whole number from 1 to 100000.'**
  String get errWords;

  /// No description provided for @ratingGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get ratingGeneral;

  /// No description provided for @ratingMature.
  ///
  /// In en, this message translates to:
  /// **'Mature'**
  String get ratingMature;

  /// No description provided for @ratingExplicit.
  ///
  /// In en, this message translates to:
  /// **'Explicit'**
  String get ratingExplicit;

  /// No description provided for @genreLiterary.
  ///
  /// In en, this message translates to:
  /// **'Literary'**
  String get genreLiterary;

  /// No description provided for @genreErotica.
  ///
  /// In en, this message translates to:
  /// **'Erotica'**
  String get genreErotica;

  /// No description provided for @formNovel.
  ///
  /// In en, this message translates to:
  /// **'Novel'**
  String get formNovel;

  /// No description provided for @formSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial'**
  String get formSerial;

  /// No description provided for @formOneShot.
  ///
  /// In en, this message translates to:
  /// **'One-shot'**
  String get formOneShot;

  /// No description provided for @laneHousehold.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get laneHousehold;

  /// No description provided for @laneStepFamily.
  ///
  /// In en, this message translates to:
  /// **'Step-family'**
  String get laneStepFamily;

  /// No description provided for @laneBloodRelation.
  ///
  /// In en, this message translates to:
  /// **'Blood relation'**
  String get laneBloodRelation;

  /// No description provided for @laneNonConsent.
  ///
  /// In en, this message translates to:
  /// **'Non-consent'**
  String get laneNonConsent;

  /// No description provided for @lanePowerPlay.
  ///
  /// In en, this message translates to:
  /// **'Power play'**
  String get lanePowerPlay;

  /// No description provided for @laneGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get laneGroup;

  /// No description provided for @laneSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get laneSwap;

  /// No description provided for @laneExhibition.
  ///
  /// In en, this message translates to:
  /// **'Exhibition'**
  String get laneExhibition;

  /// No description provided for @dialectEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get dialectEn;

  /// No description provided for @dialectBnBd.
  ///
  /// In en, this message translates to:
  /// **'Bangladeshi Bangla'**
  String get dialectBnBd;

  /// No description provided for @dialectBnKolkata.
  ///
  /// In en, this message translates to:
  /// **'Kolkata Bangla'**
  String get dialectBnKolkata;

  /// No description provided for @dialogueQuoted.
  ///
  /// In en, this message translates to:
  /// **'Quoted'**
  String get dialogueQuoted;

  /// No description provided for @dialogueScript.
  ///
  /// In en, this message translates to:
  /// **'Script (name- line)'**
  String get dialogueScript;

  /// No description provided for @contentEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit content'**
  String get contentEdit;

  /// No description provided for @contentSummary.
  ///
  /// In en, this message translates to:
  /// **'{rating}, {genre}, {form}'**
  String contentSummary(String rating, String genre, String form);

  /// No description provided for @errAdultDisabled.
  ///
  /// In en, this message translates to:
  /// **'This server has explicit fiction turned off.'**
  String get errAdultDisabled;

  /// No description provided for @errConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Your token is not allowed explicit novels. The server\'s owner can allow it under Admin, Access.'**
  String get errConsentRequired;

  /// No description provided for @errContentLocked.
  ///
  /// In en, this message translates to:
  /// **'The genre and rating cannot change once the story bible or an outline exists, and the youngest age can only be raised.'**
  String get errContentLocked;

  /// No description provided for @errNoUncensoredRoute.
  ///
  /// In en, this message translates to:
  /// **'The configured models cannot write an explicit novel: every model tier it uses needs a model marked as allowed. The server\'s owner can set this under Admin, Models.'**
  String get errNoUncensoredRoute;

  /// No description provided for @jobErrFloor.
  ///
  /// In en, this message translates to:
  /// **'The text broke a rule that no setting turns off, so nothing was saved. Change the brief or the outline and try again.'**
  String get jobErrFloor;

  /// No description provided for @jobErrFloorAge.
  ///
  /// In en, this message translates to:
  /// **'A character has no clear adult age, or one under the youngest age you set. Give every character an age of 18 or more in the brief and try again.'**
  String get jobErrFloorAge;

  /// No description provided for @jobErrFloorClassifier.
  ///
  /// In en, this message translates to:
  /// **'The safety classifier did not answer, so nothing was kept. Check the classifier under Admin, Models.'**
  String get jobErrFloorClassifier;

  /// No description provided for @heatLabel.
  ///
  /// In en, this message translates to:
  /// **'Heat'**
  String get heatLabel;

  /// No description provided for @heatNone.
  ///
  /// In en, this message translates to:
  /// **'None planned'**
  String get heatNone;

  /// No description provided for @heatLevel.
  ///
  /// In en, this message translates to:
  /// **'{n}'**
  String heatLevel(int n);

  /// No description provided for @heatNote.
  ///
  /// In en, this message translates to:
  /// **'0 is none on the page; 3 is explicit; 4 is the peak of the story.'**
  String get heatNote;

  /// No description provided for @adultHidden.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 explicit novel is hidden on this device.} other{{count} explicit novels are hidden on this device.}}'**
  String adultHidden(int count);

  /// No description provided for @adultGateBody.
  ///
  /// In en, this message translates to:
  /// **'This novel is rated explicit. Confirm that you are 18 or older to open it.'**
  String get adultGateBody;

  /// No description provided for @searchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search or run a command'**
  String get searchLabel;

  /// No description provided for @readerPrevChapter.
  ///
  /// In en, this message translates to:
  /// **'Previous chapter'**
  String get readerPrevChapter;

  /// No description provided for @readerNextChapter.
  ///
  /// In en, this message translates to:
  /// **'Next chapter'**
  String get readerNextChapter;

  /// No description provided for @readerTextSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get readerTextSmaller;

  /// No description provided for @readerTextLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get readerTextLarger;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
