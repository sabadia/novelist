// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'নভেলিস্ট';

  @override
  String get connectTitle => 'একটি সার্ভারে সংযুক্ত হন';

  @override
  String get connectIntro =>
      'নভেলিস্ট আপনার নিজের সার্ভারে চলে। এর ঠিকানা দিন, তারপর সাইন ইন করুন।';

  @override
  String get serverAddress => 'সার্ভারের ঠিকানা';

  @override
  String get serverAddressHint => 'https://novelist.example';

  @override
  String get serverNameLabel => 'নাম (ঐচ্ছিক)';

  @override
  String get checkServer => 'সার্ভার পরীক্ষা করুন';

  @override
  String get checking => 'পরীক্ষা করা হচ্ছে…';

  @override
  String get savedServers => 'সংরক্ষিত সার্ভার';

  @override
  String get forgetServer => 'এই সার্ভার ভুলে যান';

  @override
  String get urlEmpty => 'সার্ভারের ঠিকানা লিখুন।';

  @override
  String get urlBadScheme =>
      'http:// বা https:// দিয়ে শুরু হওয়া ঠিকানা ব্যবহার করুন।';

  @override
  String get urlNoHost => 'ঠিকানায় কোনো সার্ভারের নাম নেই।';

  @override
  String get urlMalformed => 'এটি সঠিক ঠিকানা নয়।';

  @override
  String get urlInsecure =>
      'এই ঠিকানা সাধারণ http ব্যবহার করে। আপনার টোকেন ও লেখা এনক্রিপ্ট ছাড়া নেটওয়ার্কে যাবে। নিজের নেটওয়ার্কের সার্ভার না হলে https ব্যবহার করুন।';

  @override
  String checkOk(String version) {
    return 'নভেলিস্ট $version-এর সাথে সংযুক্ত।';
  }

  @override
  String get checkOkNoVersion =>
      'সংযুক্ত। এই সার্ভার ১.০.২-এর চেয়ে পুরনো এবং সংস্করণ জানায়নি।';

  @override
  String checkNotReady(String reasons) {
    return 'সার্ভার চলছে কিন্তু প্রস্তুত নয়: $reasons। প্রস্তুত না হওয়া পর্যন্ত সাইন ইন ব্যর্থ হতে পারে।';
  }

  @override
  String compatAppTooOld(String version) {
    return 'এই সার্ভারের জন্য অ্যাপের সংস্করণ $version বা নতুন দরকার। অ্যাপ আপডেট করুন।';
  }

  @override
  String get compatAppNewer =>
      'এই অ্যাপ সার্ভারের জানা সংস্করণের চেয়ে নতুন। কাজ করতে পারে, তবে সুযোগ পেলে সার্ভার আপডেট করুন।';

  @override
  String compatDifferentApi(String version) {
    return 'এই সার্ভার ভিন্ন API সংস্করণ ($version) ব্যবহার করে, যার সাথে এই অ্যাপ কথা বলতে পারে না।';
  }

  @override
  String get signInWithToken => 'টোকেন';

  @override
  String get signInWithPairing => 'পেয়ারিং কোড';

  @override
  String get tokenLabel => 'অ্যাক্সেস টোকেন';

  @override
  String get tokenHint =>
      'সার্ভারের মালিকের দেওয়া টোকেনটি পেস্ট করুন (এটি nvl_ দিয়ে শুরু)।';

  @override
  String get tokenEmpty => 'একটি টোকেন পেস্ট করুন।';

  @override
  String get pairingLabel => 'পেয়ারিং কোড';

  @override
  String get pairingHint =>
      'দশটি অক্ষর ও অঙ্ক, যেমন K7M2P-9QXDT। এটি একবার, দশ মিনিটের জন্য কাজ করে।';

  @override
  String get pairingEmpty => 'পেয়ারিং কোড লিখুন।';

  @override
  String get pairingShape => 'পেয়ারিং কোড দশটি অক্ষর ও অঙ্কের।';

  @override
  String get rememberOnDevice => 'এই ডিভাইসে আমাকে মনে রাখুন';

  @override
  String get rememberWebWarning =>
      'ব্রাউজারে সংরক্ষিত টোকেনের সুরক্ষা সামান্য। শেয়ার করা কম্পিউটারে এটি বন্ধ রাখুন।';

  @override
  String get signIn => 'সাইন ইন';

  @override
  String get signingIn => 'সাইন ইন হচ্ছে…';

  @override
  String get signOut => 'সাইন আউট';

  @override
  String get signedOutTokenRejected =>
      'সার্ভার আর আপনার টোকেন গ্রহণ করছে না। এটি বাতিল বা মেয়াদোত্তীর্ণ হতে পারে। আবার সাইন ইন করুন।';

  @override
  String signedOutServerUnavailable(String server) {
    return 'আপনাকে সাইন ইন করতে $server-এ পৌঁছানো যায়নি। আপনার টোকেন এখনও সংরক্ষিত আছে।';
  }

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String requestId(String id) {
    return 'অনুরোধ আইডি: $id';
  }

  @override
  String get errUnreachable =>
      'সার্ভারে পৌঁছানো যাচ্ছে না। ঠিকানা, সার্ভার চালু আছে কি না এবং আপনার নেটওয়ার্ক দেখুন।';

  @override
  String get errTimeout => 'সার্ভার উত্তর দিতে অনেক সময় নিয়েছে।';

  @override
  String get errCertificate =>
      'সার্ভারের নিরাপত্তা সনদ গ্রহণ করা হয়নি। ঠিকানা দেখুন, অথবা সার্ভারের মালিককে সনদ ঠিক করতে বলুন।';

  @override
  String get errMixedContent =>
      'https-এ খোলা পৃষ্ঠা http সার্ভারের সাথে কথা বলতে পারে না। সার্ভারের https ঠিকানা ব্যবহার করুন।';

  @override
  String get errUnauthenticated => 'সার্ভার এই টোকেন গ্রহণ করছে না।';

  @override
  String get errTokenInvalid =>
      'টোকেনটি সঠিক নয়। এটি ভুল লেখা, বাতিল বা মেয়াদোত্তীর্ণ হতে পারে।';

  @override
  String get errPairInvalid =>
      'পেয়ারিং কোডটি সঠিক নয়। এটি ভুল লেখা, আগেই ব্যবহৃত বা দশ মিনিটের পুরনো হতে পারে। নতুন একটি চান।';

  @override
  String get errForbidden => 'আপনার টোকেনের ভূমিকা এটি করার অনুমতি দেয় না।';

  @override
  String get errNotFound => 'এটি নেই, অথবা আপনি এটি দেখতে পারেন না।';

  @override
  String get errConflict =>
      'এটি বর্তমান অবস্থার সাথে সাংঘর্ষিক, যেমন একটি কাজ ইতিমধ্যে চলছে।';

  @override
  String get errStale =>
      'খোলার পর এটি বদলে গেছে। সর্বশেষ সংস্করণ দেখতে আবার লোড করুন।';

  @override
  String get errGone => 'এটি আর নেই, যেমন মেয়াদ শেষ হওয়া এক্সপোর্ট।';

  @override
  String get errInvalid => 'আপনার দেওয়া কিছু তথ্য সঠিক নয়।';

  @override
  String errRateLimited(int seconds) {
    return 'অনেক বেশি অনুরোধ। $seconds সেকেন্ড পরে আবার চেষ্টা করুন।';
  }

  @override
  String get errRateLimitedNoWait =>
      'অনেক বেশি অনুরোধ। একটু অপেক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get errServer => 'সার্ভারে সমস্যা হয়েছে। একটু পরে আবার চেষ্টা করুন।';

  @override
  String get errUnknown => 'কিছু একটা ভুল হয়েছে।';

  @override
  String homeSignedInAs(String name, String role) {
    return '$name হিসেবে সাইন ইন ($role)';
  }

  @override
  String get roleViewer => 'দর্শক';

  @override
  String get roleEditor => 'সম্পাদক';

  @override
  String get roleOwner => 'মালিক';

  @override
  String get reload => 'আবার লোড করুন';

  @override
  String get emptyDefault => 'এখানে এখনও কিছু নেই।';

  @override
  String get loadingLabel => 'লোড হচ্ছে';

  @override
  String get navNovels => 'উপন্যাস';

  @override
  String get navSettings => 'সেটিংস';

  @override
  String get searchPlaceholder => 'খুঁজুন বা কমান্ড চালান…';

  @override
  String get commandPaletteTitle => 'কমান্ড প্যালেট';

  @override
  String get commandNoResults => 'কোনো মিলে যাওয়া কমান্ড নেই।';

  @override
  String get commandGoNovels => 'উপন্যাসে যান';

  @override
  String get commandGoSettings => 'সেটিংস খুলুন';

  @override
  String get commandThemeSystem => 'সিস্টেমের থিম ব্যবহার করুন';

  @override
  String get commandThemeLight => 'হালকা থিম ব্যবহার করুন';

  @override
  String get commandThemeDark => 'গাঢ় থিম ব্যবহার করুন';

  @override
  String get commandSwitchServer => 'সার্ভার বদলান';

  @override
  String get novelsPlaceholder => 'আপনার উপন্যাসগুলো এখানে তালিকাভুক্ত হবে।';

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get appearanceTitle => 'চেহারা';

  @override
  String get themeTitle => 'থিম';

  @override
  String get modeSystem => 'সিস্টেম';

  @override
  String get modeLight => 'হালকা';

  @override
  String get modeDark => 'গাঢ়';

  @override
  String get accentTitle => 'অ্যাকসেন্ট রং';

  @override
  String get accentSystem => 'সিস্টেম';

  @override
  String get accentMonochrome => 'সাদা-কালো';

  @override
  String get accentCustom => 'নিজের রং';

  @override
  String get accentHexLabel => 'রং (হেক্স, যেমন 7C3AED)';

  @override
  String get accentHexInvalid => 'ছয়টি হেক্স অঙ্ক লিখুন, যেমন 7C3AED।';

  @override
  String get accentAdjusted => 'লেখা পড়ার উপযোগী রাখতে সামান্য বদলানো হয়েছে।';

  @override
  String get accentNoSystem =>
      'এই ডিভাইস সিস্টেম রং দেয় না, তাই সাদা-কালো ব্যবহার হচ্ছে।';

  @override
  String get accentBlue => 'নীল';

  @override
  String get accentGray => 'ধূসর';

  @override
  String get accentGreen => 'সবুজ';

  @override
  String get accentNeutral => 'নিরপেক্ষ';

  @override
  String get accentOrange => 'কমলা';

  @override
  String get accentRed => 'লাল';

  @override
  String get accentRose => 'গোলাপি';

  @override
  String get accentSlate => 'স্লেট';

  @override
  String get accentStone => 'পাথর';

  @override
  String get accentViolet => 'বেগুনি';

  @override
  String get accentYellow => 'হলুদ';

  @override
  String get accentZinc => 'জিঙ্ক';

  @override
  String get densityTitle => 'ঘনত্ব';

  @override
  String get densityComfortable => 'স্বাচ্ছন্দ্যময়';

  @override
  String get densityCompact => 'সংক্ষিপ্ত';

  @override
  String get languageTitle => 'ভাষা';

  @override
  String get languageSystem => 'সিস্টেম';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageBangla => 'বাংলা';

  @override
  String get serversTitle => 'সার্ভার';

  @override
  String get serverInUse => 'ব্যবহৃত';

  @override
  String get aboutTitle => 'সম্পর্কে';

  @override
  String appVersionLine(String version) {
    return 'অ্যাপের সংস্করণ $version';
  }

  @override
  String serverVersionLine(String version) {
    return 'সার্ভারের সংস্করণ $version';
  }

  @override
  String get novelsTitle => 'উপন্যাস';

  @override
  String get newNovel => 'নতুন উপন্যাস';

  @override
  String get novelsEmpty =>
      'আপনার এখনও কোনো উপন্যাস নেই। শুরু করতে একটি তৈরি করুন।';

  @override
  String get novelsEmptyViewer =>
      'আপনার সাথে এখনও কোনো উপন্যাস শেয়ার করা হয়নি।';

  @override
  String get novelTitleLabel => 'শিরোনাম';

  @override
  String get novelLanguageLabel => 'উপন্যাসের ভাষা';

  @override
  String get novelLanguageNote => 'উপন্যাস তৈরির সময় একবারই ঠিক করা হয়।';

  @override
  String get novelPremiseLabel => 'মূল ভাবনা';

  @override
  String get novelPremiseHint => 'উপন্যাসটি কী নিয়ে, কয়েকটি অনুচ্ছেদে।';

  @override
  String get novelStyleLabel => 'লেখার ধরন';

  @override
  String get novelStyleHint => 'কণ্ঠস্বর, দৃষ্টিকোণ, কাল, সুর, এড়ানোর শব্দ।';

  @override
  String get novelLanguageEn => 'ইংরেজি';

  @override
  String get novelLanguageBn => 'বাংলা';

  @override
  String get createNovel => 'উপন্যাস তৈরি করুন';

  @override
  String get creating => 'তৈরি হচ্ছে…';

  @override
  String get saveChanges => 'পরিবর্তন সংরক্ষণ করুন';

  @override
  String get saving => 'সংরক্ষণ হচ্ছে…';

  @override
  String get saved => 'সংরক্ষিত।';

  @override
  String get cancel => 'বাতিল';

  @override
  String get fieldRequired => 'এটি আবশ্যক।';

  @override
  String fieldTooLong(int max, int count) {
    return 'সর্বোচ্চ $max অক্ষর ($countটি দেওয়া হয়েছে)।';
  }

  @override
  String charCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String get tabOverview => 'সারসংক্ষেপ';

  @override
  String get tabBrief => 'ব্রিফ';

  @override
  String get backToNovels => 'সব উপন্যাস';

  @override
  String get statChapters => 'অধ্যায়';

  @override
  String get statScenes => 'দৃশ্য';

  @override
  String get statWritten => 'লেখা দৃশ্য';

  @override
  String get statWords => 'শব্দ';

  @override
  String get statStale => 'পর্যালোচনার দৃশ্য';

  @override
  String get statSpent => 'খরচ';

  @override
  String get statBudget => 'বাজেট বাকি';

  @override
  String get statNoBudget => 'সীমা নেই';

  @override
  String progressLabel(int written, int total) {
    return '$totalটির মধ্যে $writtenটি দৃশ্য লেখা হয়েছে';
  }

  @override
  String runningJob(String kind) {
    return 'একটি কাজ চলছে: $kind';
  }

  @override
  String jobPaused(String status) {
    return 'একটি কাজ থেমে আছে: $status';
  }

  @override
  String get noJobs => 'কোনো কাজ চলছে না।';

  @override
  String get deleteNovel => 'উপন্যাস মুছুন';

  @override
  String deleteTitle(String title) {
    return '“$title” মুছবেন?';
  }

  @override
  String get deleteBody =>
      'এটি উপন্যাসটি, এর অধ্যায়, গদ্যের প্রতিটি সংস্করণ, ক্যানন, কাজ ও এক্সপোর্টসহ মুছে দেবে। এটি ফেরানো যায় না।';

  @override
  String get deleteTypeToConfirm => 'নিশ্চিত করতে শিরোনামটি লিখুন।';

  @override
  String get deleteConfirmButton => 'চিরতরে মুছুন';

  @override
  String get deleting => 'মুছে ফেলা হচ্ছে…';

  @override
  String get errJobRunning =>
      'এই উপন্যাসে একটি কাজ চলছে। শেষ হওয়া পর্যন্ত অপেক্ষা করুন অথবা আগে বাতিল করুন।';

  @override
  String get readOnlyNovel =>
      'আপনি এই উপন্যাস পড়তে পারেন কিন্তু বদলাতে পারেন না।';

  @override
  String get changedElsewhere =>
      'আপনি সম্পাদনা করার সময় কেউ এই উপন্যাস বদলেছেন। তাদের সংস্করণ দেখতে আবার লোড করুন; আপনার লেখা ফর্মেই আছে।';

  @override
  String get loadMore => 'আরও লোড করুন';

  @override
  String get tabOutline => 'রূপরেখা';

  @override
  String get outlineNoReorder =>
      'অধ্যায় ও দৃশ্য শেষে যোগ হয়। পুনর্বিন্যাস এখনও নেই।';

  @override
  String get addChapter => 'অধ্যায় যোগ করুন';

  @override
  String get addScene => 'দৃশ্য যোগ করুন';

  @override
  String get addSceneNote => 'দৃশ্য শুধু শেষ অধ্যায়ে যোগ করা যায়।';

  @override
  String chapterLabel(int number) {
    return 'অধ্যায় $number';
  }

  @override
  String get chapterTitleLabel => 'অধ্যায়ের শিরোনাম';

  @override
  String get chapterOutlineLabel => 'এই অধ্যায়ে কী ঘটে';

  @override
  String get editChapter => 'অধ্যায় সম্পাদনা';

  @override
  String get newChapter => 'নতুন অধ্যায়';

  @override
  String get untitledChapter => 'শিরোনামহীন';

  @override
  String sceneLabel(int number) {
    return 'দৃশ্য $number';
  }

  @override
  String get sceneBriefLabel => 'এই দৃশ্যে কী ঘটে';

  @override
  String get editScene => 'দৃশ্য সম্পাদনা';

  @override
  String get newScene => 'নতুন দৃশ্য';

  @override
  String get sceneWritten => 'লেখা হয়েছে';

  @override
  String get sceneNotWritten => 'লেখা হয়নি';

  @override
  String get sceneStale => 'পর্যালোচনা দরকার';

  @override
  String get summaryStale => 'সারসংক্ষেপ পুরনো';

  @override
  String get outlineEmpty => 'এই উপন্যাসে এখনও কোনো অধ্যায় নেই।';

  @override
  String get outlineBusy =>
      'এই উপন্যাসে একটি কাজ চলছে, তাই এখন অধ্যায় বা দৃশ্য যোগ করা যাবে না।';

  @override
  String get expand => 'দৃশ্য দেখান';

  @override
  String get collapse => 'দৃশ্য লুকান';

  @override
  String scenesCount(int count) {
    return '$countটি দৃশ্য';
  }

  @override
  String get read => 'পড়ুন';

  @override
  String get tabRead => 'পড়া';

  @override
  String get readEmpty => 'এখনও কিছু লেখা হয়নি।';

  @override
  String get readSceneNotWritten => 'এই দৃশ্য এখনও লেখা হয়নি।';

  @override
  String get readFontSize => 'লেখার আকার';

  @override
  String get readWidth => 'লাইনের প্রস্থ';

  @override
  String get readNarrow => 'সরু';

  @override
  String get readMedium => 'মাঝারি';

  @override
  String get readWide => 'চওড়া';

  @override
  String get readLoadError => 'এই দৃশ্য লোড করা যায়নি।';

  @override
  String words(int count) {
    return '$count শব্দ';
  }

  @override
  String get tabWrite => 'লেখা';

  @override
  String get writePickScene => 'লেখার জন্য একটি দৃশ্য বেছে নিন';

  @override
  String get writeNoScenes => 'আগে রূপরেখায় একটি অধ্যায় ও দৃশ্য যোগ করুন।';

  @override
  String writeBrief(String brief) {
    return 'ব্রিফ: $brief';
  }

  @override
  String get writeBriefEmpty => 'এই দৃশ্যের কোনো ব্রিফ নেই।';

  @override
  String get writeNotWrittenYet =>
      'এই দৃশ্যে এখনও কিছু লেখা হয়নি। আপনি যা সংরক্ষণ করবেন সেটিই এর প্রথম সংস্করণ হবে।';

  @override
  String get writeSave => 'সংস্করণ সংরক্ষণ করুন';

  @override
  String get writeSaving => 'সংরক্ষণ হচ্ছে…';

  @override
  String writeSavedAs(int words) {
    return 'নতুন সংস্করণ হিসেবে সংরক্ষিত ($words শব্দ)।';
  }

  @override
  String get writeUnsaved => 'অসংরক্ষিত পরিবর্তন';

  @override
  String get writeNoChanges => 'সংরক্ষণের মতো কোনো পরিবর্তন নেই।';

  @override
  String get writeEmpty => 'লেখা খালি রাখা যাবে না।';

  @override
  String writeTooLong(int count, int max) {
    return 'লেখা খুব বড়: সর্বোচ্চ $max অক্ষরের জায়গায় $countটি।';
  }

  @override
  String get writeDraftKept => 'এই দৃশ্যে আগের কিছু অসংরক্ষিত পরিবর্তন আছে।';

  @override
  String get writeDraftRestore => 'ফিরিয়ে আনুন';

  @override
  String get writeDraftDiscard => 'বাদ দিন';

  @override
  String get writeReadOnly =>
      'আপনি এই দৃশ্য পড়তে পারেন কিন্তু বদলাতে পারেন না।';

  @override
  String writeWordsChars(int words, int chars) {
    return '$words শব্দ · $chars অক্ষর';
  }

  @override
  String get conflictTitle => 'কেউ এই দৃশ্য বদলেছেন';

  @override
  String get conflictBody =>
      'আপনি লেখার সময় অন্য কেউ (বা একটি কাজ) দৃশ্যটি সংরক্ষণ করেছে। নিচে তাদের সংস্করণ ও আপনার সংস্করণের পার্থক্য দেখুন।';

  @override
  String get conflictKeepMine => 'আমারটি রাখুন';

  @override
  String get conflictKeepMineNote =>
      'আপনারটি তাদেরটির ওপরে সংরক্ষিত হয়। তাদেরটি ইতিহাসে থাকে।';

  @override
  String get conflictTakeTheirs => 'তাদেরটি নিন';

  @override
  String get conflictTakeTheirsNote => 'আপনার লেখা বাদ যায়।';

  @override
  String get conflictKeepEditing => 'সম্পাদনা চালিয়ে যান';

  @override
  String get conflictLoading => 'তাদের সংস্করণ লোড হচ্ছে…';

  @override
  String get historyTitle => 'ইতিহাস';

  @override
  String get historyEmpty => 'এখনও কোনো সংস্করণ নেই।';

  @override
  String get historyCurrent => 'বর্তমান';

  @override
  String historyStep(int step) {
    return 'ধাপ $step';
  }

  @override
  String get authorModel => 'মডেল';

  @override
  String get authorHuman => 'ব্যক্তি';

  @override
  String get historyShowChanges => 'পরিবর্তন দেখুন';

  @override
  String get historyHideChanges => 'পরিবর্তন লুকান';

  @override
  String get historyRestore => 'এই সংস্করণ ফিরিয়ে আনুন';

  @override
  String get historyRestored => 'নতুন সংস্করণ হিসেবে ফিরিয়ে আনা হয়েছে।';

  @override
  String get historyFirst => 'প্রথম সংস্করণ';

  @override
  String get historyNoChange => 'আগের সংস্করণের মতোই।';

  @override
  String get diffAdded => 'যোগ হয়েছে';

  @override
  String get diffRemoved => 'বাদ গেছে';

  @override
  String diffSummary(int added, int removed) {
    return '$addedটি শব্দ যোগ, $removedটি শব্দ বাদ';
  }

  @override
  String get reviseButton => 'আমার সম্পাদনা থেকে ক্যানন হালনাগাদ করুন';

  @override
  String get reviseTitle => 'এই দৃশ্য থেকে ক্যানন হালনাগাদ করবেন?';

  @override
  String get reviseBody =>
      'এটি একটি কাজ শুরু করে যা দৃশ্যটি এখন যেমন আছে তেমন পড়ে গল্পের তথ্য তার সঙ্গে মিলিয়ে নেয়। এটি ভাষা মডেল ব্যবহার করে, তাই খরচ হয়।';

  @override
  String get reviseBudgetLabel => 'এই কাজের খরচের সীমা (USD, ঐচ্ছিক)';

  @override
  String get reviseStart => 'কাজ শুরু করুন';

  @override
  String get reviseStarting => 'শুরু হচ্ছে…';

  @override
  String get reviseStarted =>
      'কাজটি শুরু হয়েছে। এর অগ্রগতি কাজ বিভাগে দেখা যাবে।';

  @override
  String get reviseNeedsSave =>
      'আগে পরিবর্তন সংরক্ষণ করুন: কাজটি সংরক্ষিত দৃশ্য পড়ে।';

  @override
  String get moneyInvalid =>
      '১.৫০-এর মতো একটি অঙ্ক দিন (সর্বোচ্চ ৯৯৯৯.৯৯৯৯৯৯, ছয় দশমিক পর্যন্ত)।';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get tabJobs => 'কাজ';

  @override
  String jobTitle(String kind) {
    return '$kind কাজ';
  }

  @override
  String get kindSetup => 'প্রস্তুতি';

  @override
  String get kindGenerate => 'লেখা';

  @override
  String get kindExport => 'এক্সপোর্ট';

  @override
  String get kindRepair => 'মেরামত';

  @override
  String get kindRevise => 'পুনঃপাঠ';

  @override
  String get statusQueued => 'শুরুর অপেক্ষায়';

  @override
  String get statusRunning => 'চলছে';

  @override
  String get statusWaiting => 'আপনার অনুমোদনের অপেক্ষায়';

  @override
  String get statusPaused => 'থেমে আছে: খরচের সীমা';

  @override
  String get statusSucceeded => 'শেষ হয়েছে';

  @override
  String get statusFailed => 'ব্যর্থ';

  @override
  String get statusCancelled => 'বাতিল';

  @override
  String get gateBibleName => 'গল্পের বাইবেল';

  @override
  String get gateOutlineName => 'রূপরেখা';

  @override
  String get gateSceneName => 'পরের দৃশ্য';

  @override
  String get gateChapterName => 'অধ্যায়';

  @override
  String gateTitle(String gate) {
    return '$gate অনুমোদন করবেন?';
  }

  @override
  String get gateBibleBody =>
      'গল্পের বাইবেল লেখা হয়েছে: চরিত্র, জায়গা ও তথ্য যা উপন্যাস মেনে চলবে। রূপরেখায় এগোতে অনুমোদন দিন।';

  @override
  String get gateOutlineBody =>
      'অধ্যায়ের রূপরেখা লেখা হয়েছে। পড়ুন, যা ইচ্ছা বদলান, তারপর অনুমোদন দিন।';

  @override
  String get gateSceneBody =>
      'কাজটি একটি দৃশ্যের আগে বা পরে অপেক্ষা করছে। পড়ুন বা লিখুন, তারপর এগোতে অনুমোদন দিন।';

  @override
  String get gateChapterBody =>
      'একটি অধ্যায় শেষ হয়েছে। পড়ুন, তারপর এগোতে অনুমোদন দিন।';

  @override
  String get gateUnknownBody =>
      'কাজটি অনুমোদনের অপেক্ষায়, কিন্তু সার্ভার বলছে না কোনটি। কমান্ড লাইন থেকে অনুমোদন দিন।';

  @override
  String get gateReview => 'দেখে নিন';

  @override
  String get gateApprove => 'অনুমোদন দিয়ে এগোন';

  @override
  String get gateDecline => 'প্রত্যাখ্যান';

  @override
  String get gateSent => 'আপনার উত্তর পাঠানো হয়েছে। ওয়ার্কারের অপেক্ষা।';

  @override
  String get declineTitle => 'প্রত্যাখ্যান করে কাজ থামাবেন?';

  @override
  String get declineBody =>
      'কাজটি বাতিল হিসেবে শেষ হবে। যা লেখা হয়েছে থেকে যাবে।';

  @override
  String get jobCancel => 'কাজ বাতিল করুন';

  @override
  String get jobCancelTitle => 'এই কাজ বাতিল করবেন?';

  @override
  String get jobCancelBody =>
      'কাজটি পরের ধাপের আগে থামবে। লেখা অংশ থাকবে, আর যা খরচ হয়েছে তা ফেরত আসবে না।';

  @override
  String get jobCancelConfirm => 'হ্যাঁ, বাতিল করুন';

  @override
  String get jobKeep => 'চালু রাখুন';

  @override
  String get jobResume => 'কাজ আবার চালু করুন';

  @override
  String jobStopped(String code) {
    return 'এই কাজটি $code ত্রুটি কোডে থেমেছে।';
  }

  @override
  String get budgetPausedTitle => 'খরচের সীমায় পৌঁছে গেছে';

  @override
  String budgetPausedBody(String spent) {
    return 'এই কাজে $spent খরচ হয়েছে। এগোতে সীমা বাড়ান, অথবা বাতিল করুন। উপন্যাসের সীমা হলে উপন্যাসের সেটিংসে বাড়ান।';
  }

  @override
  String get budgetNewLimit => 'এই কাজের নতুন সীমা (USD)';

  @override
  String get budgetRaise => 'সীমা বাড়িয়ে এগোন';

  @override
  String get liveConnecting => 'সংযোগ হচ্ছে…';

  @override
  String get liveNow => 'সরাসরি';

  @override
  String get liveReconnecting => 'আবার সংযোগ হচ্ছে…';

  @override
  String get livePolling => 'কয়েক সেকেন্ড পরপর দেখা হচ্ছে';

  @override
  String get liveEnded => 'অনুসরণ শেষ';

  @override
  String get liveRefused =>
      'সরাসরি হালনাগাদ প্রত্যাখ্যাত হয়েছে। আবার চেষ্টা করতে রিলোড করুন।';

  @override
  String get jobProgress => 'অগ্রগতি';

  @override
  String get jobNoEvents => 'এখনও কিছু ঘটেনি।';

  @override
  String eventStatus(String status) {
    return 'এখন: $status';
  }

  @override
  String eventBible(int characters, int facts) {
    return 'গল্পের বাইবেল লেখা হয়েছে: $charactersটি চরিত্র, $factsটি তথ্য';
  }

  @override
  String eventOutline(int chapters, int scenes) {
    return 'রূপরেখা লেখা হয়েছে: $chaptersটি অধ্যায়, $scenesটি দৃশ্য';
  }

  @override
  String eventSceneCommitted(int number, int words) {
    return 'দৃশ্য $number লেখা হয়েছে: $words শব্দ';
  }

  @override
  String eventSceneEdited(int number, int words) {
    return 'দৃশ্য $number সম্পাদক সংশোধন করেছেন: $words শব্দ';
  }

  @override
  String eventSceneNotes(int repairs, int unresolved) {
    return '$repairsটি মেরামত, $unresolvedটি অমীমাংসিত';
  }

  @override
  String eventSceneRevised(int number, int added, int retracted, int stale) {
    return 'দৃশ্য $number আবার পড়া হয়েছে: $addedটি তথ্য যোগ, $retractedটি বাতিল, $staleটি পরের দৃশ্য পর্যালোচনার';
  }

  @override
  String eventRepair(int number) {
    return 'দৃশ্য $number-এর জন্য মেরামত প্রস্তাব করা হয়েছে';
  }

  @override
  String eventExport(String format) {
    return '$format এক্সপোর্ট প্রস্তুত';
  }

  @override
  String get eventPaused => 'থেমেছে: খরচের সীমায় পৌঁছেছে';

  @override
  String get jobNone => 'এই উপন্যাসে এখনও কোনো কাজ চলেনি।';

  @override
  String get jobOpen => 'কাজ খুলুন';

  @override
  String jobSpent(String spent) {
    return 'এই কাজে খরচ: $spent';
  }

  @override
  String get setupButton => 'এই উপন্যাস প্রস্তুত করুন';

  @override
  String get setupTitle => 'উপন্যাস প্রস্তুত করুন';

  @override
  String get setupBody =>
      'একটি কাজ আপনার ব্রিফ থেকে গল্পের বাইবেল (চরিত্র, জায়গা, নিয়ম) ও তারপর অধ্যায় ও দৃশ্যের রূপরেখা লেখে। এটি ভাষা মডেল ব্যবহার করে, তাই খরচ হয়।';

  @override
  String get setupBriefLabel => 'উপন্যাসটি কী নিয়ে';

  @override
  String get setupChapters => 'অধ্যায়';

  @override
  String get setupScenes => 'প্রতি অধ্যায়ে দৃশ্য';

  @override
  String get setupGateBible => 'গল্পের বাইবেলের পর আমার অনুমোদনের জন্য থামুন';

  @override
  String get setupGateOutline => 'রূপরেখার পর আমার অনুমোদনের জন্য থামুন';

  @override
  String get jobBudgetLabel => 'এই কাজের খরচের সীমা (USD, ঐচ্ছিক)';

  @override
  String get setupStart => 'প্রস্তুতি শুরু করুন';

  @override
  String get setupStarting => 'শুরু হচ্ছে…';

  @override
  String get setupViewerOnly =>
      'আপনার ভূমিকা কাজ দেখতে পারে, শুরু করতে পারে না।';

  @override
  String numberRange(int min, int max) {
    return '$min থেকে $max-এর মধ্যে একটি সংখ্যা দিন।';
  }

  @override
  String get noModels =>
      'সার্ভারে কোনো মডেল কনফিগার করা নেই, তাই কাজ ব্যর্থ হবে। আগে সার্ভারের মালিককে একটি কনফিগার করতে হবে।';

  @override
  String get noWorker =>
      'কোনো ওয়ার্কার চলছে না। একটি চালু না হওয়া পর্যন্ত কাজ অপেক্ষা করবে।';

  @override
  String get errJobNotStarted =>
      'কাজটি এখনও শুরু হয়নি, তাই উত্তর দেওয়ার কিছু নেই।';

  @override
  String get errJobCannotResume => 'এই কাজ আবার চালু করা যাবে না।';

  @override
  String get errJobState => 'কাজটি এগিয়ে গেছে, তাই এটি আর করা যাবে না।';

  @override
  String get errStillStarting =>
      'প্রথম অনুরোধটি এখনও চলছে। একটু পরে আবার চেষ্টা করুন।';

  @override
  String get errKeyReused =>
      'ভিন্ন তথ্য দিয়ে এটি আগেই পাঠানো হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get errTierUnconfigured =>
      'এই উপন্যাস এমন মডেল স্তর চায় যা সার্ভারে কনফিগার করা নেই। উপন্যাসের মডেল সেটিংসে বদলান।';

  @override
  String get errBudgetExceeded => 'খরচের সীমা এটি অনুমোদন করে না।';

  @override
  String get jobErrOutput =>
      'একটি মডেল বারবার ব্যবহার-অযোগ্য আকারে উত্তর দিয়েছে।';

  @override
  String get jobErrRequest =>
      'মডেলের একটি অনুরোধ ব্যর্থ হয়েছে এবং কোনো বিকল্প উত্তর দিতে পারেনি।';

  @override
  String get jobErrUnpriced =>
      'একটি মডেলের দাম জানা নেই, তাই খরচ সীমিত রাখা যায়নি।';

  @override
  String get jobErrDraft =>
      'প্রতিবার খসড়া প্রত্যাখ্যাত হয়েছে, তাই কিছু সংরক্ষিত হয়নি।';

  @override
  String get jobErrTier => 'উপন্যাস এমন মডেল স্তর চায় যা সার্ভারে নেই।';

  @override
  String get jobErrEmbedding => 'আগের অংশ মনে করার মডেল ব্যর্থ হয়েছে।';

  @override
  String get jobErrContext =>
      'এই দৃশ্যের দরকারি তথ্য মডেল একবারে যতটা পড়তে পারে তার মধ্যে ধরে না।';

  @override
  String get jobErrInternal => 'একটি অপ্রত্যাশিত ব্যর্থতা।';

  @override
  String get generateTitle => 'দৃশ্য লিখুন';

  @override
  String get generateBody =>
      'একটি কাজ রূপরেখার দৃশ্যগুলোর গদ্য লেখে, প্রতিটি গল্পের তথ্যের সঙ্গে মিলিয়ে। এটি ভাষা মডেল ব্যবহার করে, তাই খরচ হয়।';

  @override
  String get generateNoChapters =>
      'লেখার মতো কিছু এখনও নেই: উপন্যাসে কোনো অধ্যায় নেই।';

  @override
  String get generateAllChapters => 'সব অধ্যায় লিখুন';

  @override
  String generateChapterRow(int number, int written, int scenes) {
    return 'অধ্যায় $number: $scenesটির মধ্যে $writtenটি দৃশ্য লেখা';
  }

  @override
  String get generatePickOne => 'অন্তত একটি অধ্যায় বেছে নিন।';

  @override
  String get generateMode => 'কতটা আপনার মত নেবে?';

  @override
  String get modeAutonomous => 'নিজে থেকে';

  @override
  String get modeAutonomousHint => 'না থেমে সব লেখে।';

  @override
  String get modeGated => 'অনুমোদনের জন্য থামবে';

  @override
  String get modeGatedHint =>
      'প্রতিটি দৃশ্য বা অধ্যায়ের পর আপনার অনুমোদন পর্যন্ত থামে।';

  @override
  String get modeCowrite => 'একসাথে লেখা';

  @override
  String get modeCowriteHint =>
      'প্রতিটি অলেখা দৃশ্যের আগে থামে, যাতে আপনি নির্দেশ দিতে বা নিজে লিখতে পারেন। আপনার লেখা পড়া হয়, বদলে ফেলা হয় না।';

  @override
  String get gateAfterScene => 'প্রতিটি দৃশ্যের পর থামুন';

  @override
  String get gateAfterChapter => 'প্রতিটি অধ্যায়ের পর থামুন';

  @override
  String get generatePickGate => 'কখন থামবে বেছে নিন।';

  @override
  String get generateForceEditor =>
      'প্রতিটি দৃশ্যে সম্পাদনা চালান, ভালোগুলোতেও';

  @override
  String get generateStart => 'লেখা শুরু করুন';

  @override
  String get generateButton => 'দৃশ্য লিখুন';

  @override
  String get gateWrite => 'লিখুন বা সম্পাদনা করুন';

  @override
  String get tabSpend => 'খরচ ও মডেল';

  @override
  String get spendTitle => 'এই উপন্যাসে যা খরচ হয়েছে';

  @override
  String get spendTotal => 'সীমার হিসাবে ধরা';

  @override
  String get spendCap => 'সীমা';

  @override
  String get spendRemaining => 'বাকি';

  @override
  String get spendSettled => 'বিল হয়েছে';

  @override
  String get spendInFlight => 'চলমান কাজের জন্য সংরক্ষিত';

  @override
  String get spendUnresolved => 'বিল হতে পারে, নিশ্চিত হয়নি';

  @override
  String get spendPerThousand => 'প্রতি ১,০০০ শব্দে';

  @override
  String get spendByRole => 'ভূমিকা অনুযায়ী';

  @override
  String get spendNone => 'এখনও কিছু খরচ হয়নি।';

  @override
  String spendRoleLine(int calls, String input, String output) {
    return '$callsটি কল, $input টোকেন গেছে, $output টোকেন এসেছে';
  }

  @override
  String get novelSettingsTitle => 'খরচের সীমা ও মডেল';

  @override
  String get settingsOwnerOnly => 'শুধু এই উপন্যাসের মালিক এগুলো বদলাতে পারেন।';

  @override
  String get capLabel =>
      'এই উপন্যাসের মোট খরচের সীমা (USD, সীমা না চাইলে খালি)';

  @override
  String get capInvalid =>
      '৫ বা ১২.৫০-এর মতো একটি অঙ্ক দিন (সর্বোচ্চ ৯৯৯৯৯৯.৯৯৯৯৯৯)।';

  @override
  String capBelowSpent(String spent) {
    return 'এরই মধ্যে $spent ধরা হয়েছে, তাই এই সীমা সব নতুন কাজ বন্ধ করে দেবে।';
  }

  @override
  String get tiersTitle => 'কোন ভূমিকা কোন মডেল ব্যবহার করে';

  @override
  String tierDefault(String tier) {
    return 'ডিফল্ট ($tier)';
  }

  @override
  String get tierPremium => 'প্রিমিয়াম';

  @override
  String get tierStandard => 'স্ট্যান্ডার্ড';

  @override
  String get tierEconomy => 'ইকোনমি';

  @override
  String get tierLocal => 'লোকাল';

  @override
  String tierMissing(String tier) {
    return '$tier (কনফিগার করা নেই)';
  }

  @override
  String tiersUnconfigured(String roles) {
    return 'এই ভূমিকাগুলো এমন স্তর ব্যবহার করবে যা সার্ভারে কনফিগার করা নেই, তাই কাজ ব্যর্থ হবে: $roles।';
  }

  @override
  String tierModels(String tier, String models) {
    return '$tier: $models';
  }

  @override
  String get roleArchitect => 'গল্পের স্থপতি';

  @override
  String get roleOutliner => 'রূপরেখাকার';

  @override
  String get rolePlanner => 'দৃশ্য পরিকল্পক';

  @override
  String get roleNovelist => 'লেখক';

  @override
  String get roleExtractor => 'তথ্য আহরক';

  @override
  String get roleValidator => 'যাচাইকারী';

  @override
  String get roleImpact => 'প্রভাব যাচাইকারী';

  @override
  String get roleSummarizer => 'সারসংক্ষেপকারী';

  @override
  String get roleLineEditor => 'সম্পাদক';

  @override
  String get spendOpen => 'খরচ খুলুন';

  @override
  String get editorsOnly => 'খরচ শুধু সম্পাদক ও মালিকরা দেখতে পান।';

  @override
  String get jobsHistory => 'সব কাজ';

  @override
  String get jobsHistoryHide => 'কাজে ফিরুন';

  @override
  String jobsStartedAt(String when) {
    return 'শুরু $when';
  }

  @override
  String get tabBible => 'বাইবেল';

  @override
  String get bibleCharacters => 'চরিত্র';

  @override
  String get biblePlaces => 'জায়গা';

  @override
  String get bibleItems => 'বস্তু';

  @override
  String get bibleGroups => 'দল';

  @override
  String get bibleRules => 'জগতের নিয়ম';

  @override
  String get bibleArcs => 'কাহিনির ধারা';

  @override
  String get bibleAdd => 'যোগ করুন';

  @override
  String get bibleEmpty => 'এখানে এখনও কিছু নেই।';

  @override
  String get bibleNew => 'নতুন ভুক্তি';

  @override
  String get bibleEdit => 'সম্পাদনা';

  @override
  String get bibleDelete => 'মুছুন';

  @override
  String get bibleKindLabel => 'ধরন';

  @override
  String get kindCharacter => 'চরিত্র';

  @override
  String get kindLocation => 'জায়গা';

  @override
  String get kindItem => 'বস্তু';

  @override
  String get kindGroup => 'দল';

  @override
  String get bibleNameLabel => 'নাম';

  @override
  String get bibleAliasesLabel => 'অন্য নাম, প্রতি লাইনে একটি';

  @override
  String bibleAliasesTooMany(int max) {
    return 'সর্বোচ্চ $maxটি অন্য নাম।';
  }

  @override
  String get bibleDescriptionLabel => 'বর্ণনা';

  @override
  String bibleAliases(String names) {
    return 'আরও নাম: $names';
  }

  @override
  String bibleDeleteTitle(String name) {
    return '“$name” মুছবেন?';
  }

  @override
  String get bibleDeleteBody =>
      'গল্পের বাইবেল থেকে ভুক্তিটি সরে যাবে। এটি ফেরানো যায় না।';

  @override
  String get errEntityInUse =>
      'গল্পের তথ্য এখনও এটিকে উল্লেখ করে, তাই মোছা যাবে না।';

  @override
  String get bibleLoadTheirs => 'তাদের সংস্করণ লোড করুন';

  @override
  String get bibleStale => 'আপনি সম্পাদনা করার সময় কেউ এই ভুক্তি বদলেছেন।';

  @override
  String get rulesHint => 'জগত সম্পর্কে তথ্য যা প্রতিটি দৃশ্যকে মানতে হবে।';

  @override
  String get arcsHint => 'গল্পের মূল ধারাগুলো।';

  @override
  String get listAddLine => 'একটি লাইন যোগ করুন';

  @override
  String get listRemoveLine => 'সরান';

  @override
  String get listEmptyLine => 'কিছু লিখুন অথবা লাইনটি সরান।';

  @override
  String listFull(int max) {
    return 'সর্বোচ্চ $maxটি লাইন।';
  }

  @override
  String get bibleThreads => 'কাহিনির সূত্র';

  @override
  String get bibleForeshadowing => 'পূর্বাভাস';

  @override
  String get threadsHint =>
      'গল্প যে প্রশ্ন ও ঘটনাক্রম খুলেছে এবং শেষ করতে হবে।';

  @override
  String get foreshadowHint =>
      'আগে রোপণ করা বিষয়, যার পরিণতি গল্পকে দিতে হবে।';

  @override
  String get storyOpen => 'খোলা';

  @override
  String get storyResolved => 'মীমাংসিত';

  @override
  String get storyAll => 'সব';

  @override
  String get storyNewThread => 'নতুন কাহিনি-সূত্র';

  @override
  String get storyNewForeshadow => 'নতুন পূর্বাভাস';

  @override
  String get storyTextLabel => 'বিষয়টি কী';

  @override
  String get storyOpensLabel => 'কোন দৃশ্যে শুরু (খালি: শুরু থেকেই)';

  @override
  String get storyFromStart => 'শুরু থেকেই';

  @override
  String storyOpenedIn(int scene) {
    return 'দৃশ্য $scene-এ শুরু';
  }

  @override
  String storyResolvedIn(int scene) {
    return 'দৃশ্য $scene-এ মীমাংসা';
  }

  @override
  String get storyResolve => 'মীমাংসা করুন';

  @override
  String get storyResolveTitle => 'কোন দৃশ্যে এর মীমাংসা?';

  @override
  String get storyResolveLabel => 'দৃশ্য নম্বর';

  @override
  String storySceneNumber(int min) {
    return '$min বা তার বেশি একটি দৃশ্য নম্বর দিন।';
  }

  @override
  String get storyDeleteTitle => 'এই ভুক্তিটি মুছবেন?';

  @override
  String get storyDeleteBody =>
      'ভুল হলে এটি ব্যবহার করুন। গল্পে এর নিষ্পত্তি হয়েছে বোঝাতে মীমাংসা করুন।';

  @override
  String get tabCanon => 'ক্যানন';

  @override
  String get canonHint =>
      'গল্পে যা কিছু প্রতিষ্ঠিত: গদ্য থেকে যা পড়া হয়েছে এবং আপনি যা বলেছেন।';

  @override
  String get canonSearchLabel => 'তথ্যের শব্দ';

  @override
  String get canonSearch => 'খুঁজুন';

  @override
  String get canonAbout => 'কার সম্পর্কে';

  @override
  String get canonAny => 'যেকোনো';

  @override
  String get canonKind => 'ধরন';

  @override
  String get canonStatus => 'অবস্থা';

  @override
  String get canonOrigin => 'উৎস';

  @override
  String get canonAsOf => 'যে দৃশ্যে প্রযোজ্য';

  @override
  String get kindFact => 'তথ্য';

  @override
  String get kindBelief => 'বিশ্বাস';

  @override
  String get kindPlan => 'পরিকল্পনা';

  @override
  String get kindRule => 'নিয়ম';

  @override
  String get kindForeshadow => 'পূর্বাভাস';

  @override
  String get statusActive => 'সক্রিয়';

  @override
  String get statusStale => 'যাচাই দরকার';

  @override
  String get statusRetracted => 'প্রত্যাহৃত';

  @override
  String get originExtracted => 'গদ্য থেকে পড়া';

  @override
  String get originAuthor => 'লেখকের বলা';

  @override
  String get canonFrom => 'শুরু থেকে';

  @override
  String canonFromScene(int from) {
    return 'দৃশ্য $from থেকে';
  }

  @override
  String canonUntil(int to) {
    return 'দৃশ্য $to পর্যন্ত';
  }

  @override
  String canonKnownTo(String names) {
    return 'জানে: $names';
  }

  @override
  String get canonDetails => 'বিস্তারিত';

  @override
  String get canonEvidence => 'যেখান থেকে পড়া';

  @override
  String get canonNoEvidence => 'এই তথ্যের জন্য কোনো গদ্য উদ্ধৃত নেই।';

  @override
  String canonEvidenceScene(int scene) {
    return 'দৃশ্য $scene';
  }

  @override
  String get canonEvidenceGone => 'উদ্ধৃত লেখা পাওয়া যাচ্ছে না।';

  @override
  String get canonState => 'একটি তথ্য বলুন';

  @override
  String get canonPredicate => 'কী বলা হচ্ছে (যেমন located_at)';

  @override
  String get canonPredicateInvalid =>
      'ছোট হাতের ইংরেজি অক্ষর, সংখ্যা ও _ ব্যবহার করুন, শুরুতে অক্ষর।';

  @override
  String get canonObjectEntity => 'একটি ভুক্তিকে নির্দেশ করে';

  @override
  String get canonObjectValue => 'একটি মান';

  @override
  String get canonValueLabel => 'মান';

  @override
  String get canonEntryLabel => 'ভুক্তি';

  @override
  String get canonFromLabel => 'কোন দৃশ্য থেকে (খালি: শুরু)';

  @override
  String get canonUntilLabel => 'কোন দৃশ্য পর্যন্ত (খালি: এখনও)';

  @override
  String get canonKnownLabel => 'কে জানে';

  @override
  String get canonEveryone => 'সবাই';

  @override
  String get canonChoose => 'একটি বেছে নিন';

  @override
  String get canonNoEntities => 'আগে গল্পের বাইবেলে চরিত্র বা জায়গা যোগ করুন।';

  @override
  String get canonClose => 'আর প্রযোজ্য নয়…';

  @override
  String get canonCloseTitle => 'কোন দৃশ্য থেকে এটি আর প্রযোজ্য নয়?';

  @override
  String get canonRetract => 'প্রত্যাহার';

  @override
  String get canonRetractTitle => 'এই তথ্য প্রত্যাহার করবেন?';

  @override
  String get canonRetractBody =>
      'এর ওপর আর নির্ভর করা হবে না। যা কখনও সত্য ছিল না তার জন্য ব্যবহার করুন।';

  @override
  String get errCanonUnknownEntity => 'এখানে উল্লেখিত একটি ভুক্তি আর নেই।';

  @override
  String get errCanonClose =>
      'এই তথ্য এভাবে বদলানো যাবে না; হয়তো আগেই শেষ বা প্রত্যাহৃত।';

  @override
  String get tabReview => 'পর্যালোচনা';

  @override
  String get impactTitle => 'সম্পাদনার পরে যেসব দৃশ্য পিছিয়ে থাকতে পারে';

  @override
  String get impactHint =>
      'কোনো দৃশ্য বদলালে পুরনো তথ্যের ওপর নির্ভরশীল পরের দৃশ্যগুলো এখানে আসে।';

  @override
  String get impactNone => 'পর্যালোচনার কিছু নেই।';

  @override
  String impactChanged(String name, String predicate) {
    return '$name: “$predicate” বদলেছে';
  }

  @override
  String impactMentions(String name) {
    return '$name-এর উল্লেখ আছে, যা বদলেছে';
  }

  @override
  String get impactDeletedEntry => 'একটি সরানো ভুক্তি';

  @override
  String impactCause(int scene) {
    return 'দৃশ্য $scene-এর সম্পাদনার কারণে';
  }

  @override
  String get impactFine => 'যেমন আছে ঠিক আছে';

  @override
  String get impactOpen => 'দৃশ্যটি খুলুন';

  @override
  String repairPropose(int count) {
    return '$countটি দৃশ্যের মেরামত প্রস্তাব করুন';
  }

  @override
  String get repairProposeHint =>
      'একটি কাজ প্রতিটি বাছাই করা দৃশ্যের নতুন সংস্করণ প্রস্তাব করে। আপনি অনুমোদন না করলে কিছু বদলায় না।';

  @override
  String get repairsTitle => 'প্রস্তাবিত মেরামত';

  @override
  String get repairsNone => 'কোনো প্রস্তাবিত মেরামত নেই।';

  @override
  String get repairsShowAll => 'সিদ্ধান্ত হওয়াগুলোও দেখান';

  @override
  String repairScene(int scene) {
    return 'দৃশ্য $scene';
  }

  @override
  String repairUnresolved(int count) {
    return '$countটি সমস্যা রয়ে গেছে';
  }

  @override
  String get repairClean => 'কোনো সমস্যা দেখা যায়নি';

  @override
  String get repairProposed => 'প্রস্তাবিত';

  @override
  String get repairApproved => 'অনুমোদিত';

  @override
  String get repairRejected => 'প্রত্যাখ্যাত';

  @override
  String get repairSuperseded => 'প্রতিস্থাপিত';

  @override
  String get repairReview => 'দেখুন';

  @override
  String get repairApprove => 'এই সংস্করণ প্রকাশ করুন';

  @override
  String get repairReject => 'প্রত্যাখ্যান';

  @override
  String get repairFullText => 'পুরো প্রস্তাবিত লেখা দেখান';

  @override
  String get repairChanges => 'পরিবর্তন দেখান';

  @override
  String get errRepairNotProposed => 'এই মেরামতের সিদ্ধান্ত আগেই হয়ে গেছে।';

  @override
  String get errRepairStale =>
      'এই মেরামত লেখার পর দৃশ্যটি বদলেছে, তাই প্রকাশ করা যাবে না।';

  @override
  String get tabBranches => 'শাখা';

  @override
  String get branchesHint =>
      'শাখা হলো বেছে নেওয়া একটি জায়গা থেকে গল্পের আরেকটি সংস্করণ। মূল ধারা যেমন আছে তেমনই থাকে।';

  @override
  String get branchMain => 'মূল ধারা';

  @override
  String branchFrom(String parent) {
    return '$parent থেকে শাখা';
  }

  @override
  String branchShares(int scene) {
    return 'দৃশ্য $scene পর্যন্ত ভাগাভাগি';
  }

  @override
  String get branchSharesAll => 'সব দৃশ্য নিয়ে শুরু';

  @override
  String branchScenes(int count) {
    return 'গদ্যসহ $countটি দৃশ্য';
  }

  @override
  String get branchCurrent => 'এখানে কাজ হচ্ছে';

  @override
  String get branchSwitch => 'এতে কাজ করুন';

  @override
  String get branchFork => 'নতুন শাখা';

  @override
  String get branchNameLabel => 'নাম (ইংরেজি অক্ষর, সংখ্যা, . _ -)';

  @override
  String get branchNameInvalid =>
      'অক্ষর বা সংখ্যা দিয়ে শুরু করুন; অক্ষর, সংখ্যা, . _ - (সর্বোচ্চ ৬৪)।';

  @override
  String get branchFromLabel => 'কোথা থেকে';

  @override
  String get branchAtLabel =>
      'কত নম্বর দৃশ্য পর্যন্ত রাখবেন (খালি: সব; ০: কোনোটি নয়)';

  @override
  String get errBranchName => 'এই নামে একটি শাখা আগেই আছে।';

  @override
  String branchOn(String name) {
    return 'আপনি “$name” শাখায় কাজ করছেন।';
  }

  @override
  String get branchBack => 'মূল ধারায় ফিরুন';

  @override
  String get compareTitle => 'শাখাগুলোর মধ্যে একটি দৃশ্য তুলনা করুন';

  @override
  String get compareScene => 'দৃশ্য নম্বর';

  @override
  String get compareLeft => 'এখান থেকে';

  @override
  String get compareRight => 'এর সঙ্গে';

  @override
  String get compareRun => 'তুলনা করুন';

  @override
  String get compareNoScene => 'এই নম্বরের কোনো দৃশ্য নেই।';

  @override
  String get compareSame => 'দুটোতেই একই লেখা।';

  @override
  String get tabExports => 'এক্সপোর্ট';

  @override
  String get exportsHint =>
      'পুরো পাণ্ডুলিপি একটি ফাইলে। এক্সপোর্ট কিছুদিন পর মেয়াদোত্তীর্ণ হয়; হলে নতুন একটি বানান।';

  @override
  String get exportMake => 'একটি এক্সপোর্ট বানান';

  @override
  String get exportFormat => 'ফরম্যাট';

  @override
  String get exportsNone => 'এখনও কোনো এক্সপোর্ট নেই।';

  @override
  String get exportDownload => 'ডাউনলোড';

  @override
  String get exportDownloading => 'ডাউনলোড হচ্ছে…';

  @override
  String exportSaved(String name) {
    return '$name সংরক্ষিত।';
  }

  @override
  String get exportExpired => 'মেয়াদ শেষ';

  @override
  String exportExpires(String when) {
    return 'মেয়াদ $when';
  }

  @override
  String exportDetails(String words, String size) {
    return '$words শব্দ · $size';
  }

  @override
  String get exportSaveFailed => 'ফাইলটি সংরক্ষণ করা যায়নি।';

  @override
  String get exportsGo => 'এক্সপোর্টে যান';

  @override
  String get tokenNotSaved =>
      'এই ডিভাইসে আপনার টোকেন সংরক্ষণ করা যায়নি, তাই পরের বার আবার সাইন ইন করতে হবে।';

  @override
  String get adminProviders => 'প্রোভাইডার';

  @override
  String get providersHint =>
      'প্রোভাইডার সংযোগ হলো মডেল যেখানে ডাকা হয় এবং যে কী দিয়ে সাইন ইন হয়। মডেলগুলো মডেল পাতায় ঠিক করা হয় এবং একটি সংযোগকে নির্দেশ করে।';

  @override
  String get secretStoreOff =>
      'এই সার্ভারে কোনো গোপন কী সেট করা নেই (NOVELIST_SECRET_KEY), তাই এটি প্রোভাইডারের কী রাখতে পারে না। সেট করে সার্ভার আবার চালু করুন।';

  @override
  String secretStoreUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countটি রাখা কী পড়া যাচ্ছে না: সার্ভারের গোপন কী বদলেছে। আবার দিন।',
      one: '১টি রাখা কী পড়া যাচ্ছে না: সার্ভারের গোপন কী বদলেছে। আবার দিন।',
    );
    return '$_temp0';
  }

  @override
  String get providerNew => 'নতুন প্রোভাইডার';

  @override
  String get providerEdit => 'সম্পাদনা';

  @override
  String get providerSave => 'সংরক্ষণ';

  @override
  String get providerName => 'নাম';

  @override
  String get providerKind => 'ধরন';

  @override
  String get providerUrl => 'ঠিকানা';

  @override
  String get providerUrlHint => 'https://… (শুধু এই কম্পিউটারের জন্য http)';

  @override
  String get providerUrlInvalid =>
      'https:// ঠিকানা দিন; http শুধু localhost এর জন্য চলে।';

  @override
  String get providerUrlNeeded => 'এই ধরনের সংযোগের জন্য একটি ঠিকানা লাগে।';

  @override
  String get providerKey => 'এপিআই কী';

  @override
  String get providerKeyHint =>
      'সার্ভারে সিল করা অবস্থায় থাকে। আর কখনো দেখানো হয় না।';

  @override
  String get providerKeyStored => 'একটি কী রাখা আছে';

  @override
  String get providerKeyNone => 'কোনো কী নেই';

  @override
  String get providerKeyUnreadable => 'রাখা কী পড়া যাচ্ছে না';

  @override
  String get providerSetKey => 'কী দিন';

  @override
  String get providerReplaceKey => 'কী বদলান';

  @override
  String get providerClearKey => 'কী সরান';

  @override
  String get providerDelete => 'মুছুন';

  @override
  String providerDeleteConfirm(String name) {
    return '“$name” মুছবেন? এর রাখা কীও মুছে যাবে।';
  }

  @override
  String get providersNone => 'এখনও কোনো প্রোভাইডার নেই।';

  @override
  String get kindAnthropic => 'Anthropic';

  @override
  String get kindGemini => 'Google Gemini';

  @override
  String get kindOpenai => 'OpenAI-সামঞ্জস্যপূর্ণ';

  @override
  String get kindOllama => 'Ollama (এই নেটওয়ার্ক)';

  @override
  String get errProviderInUse =>
      'সংরক্ষিত মডেল কনফিগারেশন এখনও এই সংযোগ ব্যবহার করে। আগে কনফিগারেশন বদলান।';

  @override
  String get errProviderName => 'এই নামে একটি প্রোভাইডার আছে।';

  @override
  String get errSecretStore => 'এই সার্ভারে গোপন কী নেই, তাই কী রাখা যায় না।';

  @override
  String get navAdmin => 'প্রশাসন';

  @override
  String get adminAccess => 'প্রবেশাধিকার';

  @override
  String get adminOwnerOnly => 'প্রশাসনের জন্য মালিকের টোকেন লাগে।';

  @override
  String get accessHint =>
      'টোকেন ঠিক করে কে এই সার্ভার ব্যবহার করতে পারবে এবং কোন উপন্যাসে পৌঁছাতে পারবে। টোকেনের গোপন মান বানানোর সময় শুধু একবার দেখানো হয়।';

  @override
  String get tokenNew => 'নতুন টোকেন';

  @override
  String get tokenPair => 'ডিভাইস যুক্ত করুন';

  @override
  String get tokenName => 'নাম';

  @override
  String get tokenNameHint => 'এটি কীসের জন্য, যেমন “ফোন”';

  @override
  String get tokenRole => 'ভূমিকা';

  @override
  String get tokenExpiry => 'এত দিন পর কাজ করা বন্ধ হবে (খালি: কখনো না)';

  @override
  String get tokenExpiryInvalid => '১ থেকে ৩৬৫০ এর মধ্যে পূর্ণসংখ্যার দিন।';

  @override
  String get tokenNameRequired => 'একটি নাম দিন।';

  @override
  String get tokenAdultOption => 'স্পষ্ট যৌন উপন্যাস দেখতে ও লিখতে পারবে';

  @override
  String get tokenRevoked => 'বাতিল';

  @override
  String get tokenThis => 'এই ডিভাইস';

  @override
  String tokenExpires(String when) {
    return 'মেয়াদ $when';
  }

  @override
  String get tokenNoExpiry => 'মেয়াদ শেষ হয় না';

  @override
  String tokenReaches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি উপন্যাসে পৌঁছায়',
      one: '১টি উপন্যাসে পৌঁছায়',
      zero: 'কোনো উপন্যাসে পৌঁছায় না',
    );
    return '$_temp0';
  }

  @override
  String get tokenReachesAll => 'সব উপন্যাসে পৌঁছায়';

  @override
  String get tokenRevoke => 'বাতিল করুন';

  @override
  String tokenRevokeConfirm(String name) {
    return '“$name” বাতিল করবেন? এটি সঙ্গে সঙ্গে কাজ করা বন্ধ করবে এবং আর চালু করা যাবে না।';
  }

  @override
  String get tokenSecretTitle => 'এখনই টোকেনটি কপি করুন';

  @override
  String get tokenSecretHint =>
      'এটি শুধু এই একবারই দেখানো হয়। নিরাপদ জায়গায় রাখুন: যার কাছে এটি থাকবে তার এই প্রবেশাধিকার থাকবে।';

  @override
  String get tokenCopy => 'কপি';

  @override
  String get tokenCopied => 'কপি হয়েছে';

  @override
  String get pairTitle => 'ডিভাইস যুক্ত করুন';

  @override
  String get pairHint =>
      'একটি কোড যা একবারই কাজ করে, দশ মিনিটের মধ্যে। অন্য ডিভাইসে পেয়ারিং কোড দিয়ে সাইন ইন করুন।';

  @override
  String get pairCode => 'পেয়ারিং কোড';

  @override
  String get pairQr => 'কিউআর কোডের লিংক: সার্ভার ও কোড';

  @override
  String pairExpires(String when) {
    return 'একবার কাজ করে, $when পর্যন্ত।';
  }

  @override
  String get grantsTitle => 'উপন্যাসে প্রবেশাধিকার';

  @override
  String get grantsOpen => 'উপন্যাস';

  @override
  String get grantsNone => 'কিছু নেই: এই টোকেন কোনো উপন্যাসে পৌঁছায় না।';

  @override
  String get grantsAll => 'মালিকের টোকেন সব উপন্যাসে পৌঁছায়।';

  @override
  String get grantAdd => 'যোগ করুন';

  @override
  String get grantRemove => 'সরান';

  @override
  String get grantNovel => 'উপন্যাস';

  @override
  String get tokenAdultAllowed => 'স্পষ্ট যৌন উপন্যাস অনুমোদিত';

  @override
  String get tokenAdultNot => 'স্পষ্ট যৌন উপন্যাস অনুমোদিত নয়';

  @override
  String get tokensNone => 'কোনো টোকেন নেই।';

  @override
  String get adminTitle => 'প্রশাসন';

  @override
  String get adminAudit => 'পরিবর্তন';

  @override
  String get auditHint =>
      'সার্ভারের কনফিগারেশন কে বদলেছে এবং কোন ঘরগুলো। মান ও কী কখনো রাখা হয় না।';

  @override
  String get auditNone => 'এখনও কিছু বদলানো হয়নি।';

  @override
  String auditBy(String name) {
    return '$name এর দ্বারা';
  }

  @override
  String get adminStatus => 'অবস্থা';

  @override
  String get statusHint =>
      'জব চালানো ওয়ার্কার আছে কি না, কতগুলো জব অপেক্ষায়, এবং কোনো মডেল ঠিক করা আছে কি না।';

  @override
  String get statusRefresh => 'রিফ্রেশ';

  @override
  String get statusWorkers => 'ওয়ার্কার';

  @override
  String statusNoWorkers(int seconds) {
    return 'গত $seconds সেকেন্ডে কোনো ওয়ার্কার সাড়া দেয়নি, তাই শুরু হওয়া জব অপেক্ষা করে।';
  }

  @override
  String statusWorkerLine(String id, String version, String when) {
    return '$id: সংস্করণ $version, শেষ দেখা $when';
  }

  @override
  String statusQueue(int queued, int running) {
    return '$queuedটি অপেক্ষায়, $runningটি চলছে';
  }

  @override
  String get statusModels => 'মডেল সেটআপ';

  @override
  String get statusModelsOk => 'অন্তত একটি টিয়ার ঠিক করা আছে।';

  @override
  String get statusModelsNone => 'কোনো টিয়ার ঠিক করা নেই, তাই জব ব্যর্থ হবে।';

  @override
  String get statusModelsUnknown => 'এই সার্ভার বলতে পারছে না।';

  @override
  String statusConfigVersion(int version) {
    return 'কনফিগারেশন সংস্করণ $version';
  }

  @override
  String get bannerNoWorker =>
      'কোনো ওয়ার্কার চলছে না, তাই আপনার শুরু করা জব অপেক্ষা করবে।';

  @override
  String get bannerNoModels => 'কোনো মডেল ঠিক করা নেই, তাই জব ব্যর্থ হবে।';

  @override
  String get bannerStatus => 'অবস্থা দেখুন';

  @override
  String get bannerModels => 'মডেল ঠিক করুন';

  @override
  String get adminModels => 'মডেল';

  @override
  String get adminLimits => 'সীমা';

  @override
  String get modelsHint =>
      'একটি টিয়ার হলো ক্রমানুসারে চেষ্টা করা মডেলের তালিকা: প্রথমটি ব্যবহার হয়, বাকিগুলো বিকল্প। ভূমিকাগুলো ডিফল্টভাবে premium ও economy ব্যবহার করে; উপন্যাস অন্যগুলোও বেছে নিতে পারে।';

  @override
  String get modelsSourceDatabase =>
      'এই সার্ভারে সংরক্ষিত। এখন থেকে শুরু হওয়া প্রতিটি কাজে ওয়ার্কার এটি ব্যবহার করে।';

  @override
  String get modelsSourceFile =>
      'সার্ভারের মডেল ফাইল থেকে পড়া। এখানে সংরক্ষণ করলে ফাইলের জায়গা নেয়।';

  @override
  String get modelsSourceNone =>
      'এখনও কিছু ঠিক করা নেই, তাই কোনো কাজ মডেল চালাতে পারবে না।';

  @override
  String get modelsSave => 'সংরক্ষণ';

  @override
  String get modelsCheck => 'যাচাই';

  @override
  String get modelsDiscard => 'পরিবর্তন বাতিল';

  @override
  String get modelsUseFile => 'মডেল ফাইল আবার ব্যবহার করুন';

  @override
  String get modelsUseFileConfirm =>
      'সার্ভারে সংরক্ষিত কনফিগারেশন ভুলে গিয়ে আবার মডেল ফাইল ব্যবহার করবেন?';

  @override
  String get modelsImport => 'মডেল ফাইল আমদানি করুন';

  @override
  String get modelsUnsaved => 'অসংরক্ষিত পরিবর্তন';

  @override
  String get modelsSaved =>
      'সংরক্ষিত। এখন থেকে শুরু হওয়া কাজ এটি ব্যবহার করবে।';

  @override
  String modelsImported(int created, int reused, int keys) {
    return 'আমদানি হয়েছে: $createdটি নতুন ও $reusedটি বিদ্যমান সংযোগ, $keysটি কী রাখা হয়েছে।';
  }

  @override
  String get tierEmpty => 'কোনো মডেল নেই: এই টিয়ার ঠিক করা নেই।';

  @override
  String get entryProvider => 'সংযোগ';

  @override
  String get entryModel => 'মডেল';

  @override
  String get entryPriceRef => 'মূল্য সূত্র';

  @override
  String get entryPriceRefHint => 'মূল্য তালিকার provider:model';

  @override
  String get entryRateIn => 'ইনপুট, প্রতি মিলিয়ন টোকেনে ডলার';

  @override
  String get entryRateOut => 'আউটপুট, প্রতি মিলিয়ন টোকেনে ডলার';

  @override
  String get entryPriceNote =>
      'মূল্য তালিকা এই নামে মডেলটি না চিনলে একটি মূল্য সূত্র বা দুটি হারই দিন।';

  @override
  String get entryUncensored =>
      'স্পষ্ট যৌন কথাসাহিত্য লিখতে অনুমোদিত (আপনার ঘোষণা)';

  @override
  String get entryPrompted => 'মডেল টুল কল উপেক্ষা করে: প্রম্পটে JSON চান';

  @override
  String get entryUp => 'উপরে সরান';

  @override
  String get entryDown => 'নিচে সরান';

  @override
  String get entryRemove => 'সরান';

  @override
  String get entryAdd => 'মডেল যোগ করুন';

  @override
  String get entryFirst => 'প্রথমে চেষ্টা';

  @override
  String entryFallback(int n) {
    return 'বিকল্প $n';
  }

  @override
  String get errModelName => 'স্পেস ছাড়া নাম, সর্বোচ্চ ২০০ অক্ষর।';

  @override
  String get errPriceRef => 'স্পেস ছাড়া provider:model আকারে লিখুন।';

  @override
  String get errRate =>
      '১.৫ এর মতো একটি পরিমাণ, ১০,০০,০০০ এর কম, সর্বোচ্চ ছয় দশমিক ঘর।';

  @override
  String get errBothRates => 'দুটি হারই দিন, অথবা কোনোটিই নয়।';

  @override
  String get errPickConnection => 'একটি সংযোগ বাছুন।';

  @override
  String get embeddingTitle => 'এমবেডিং মডেল';

  @override
  String get embeddingHint =>
      'অর্থ দিয়ে অংশ খুঁজতে ব্যবহৃত। ডেটাবেস কলাম ১০২৪ চওড়া, তাই মডেলকে ঠিক ১০২৪টি সংখ্যা দিতে হবে। না থাকলে উপন্যাস ভেক্টর স্মরণ ছাড়া চলে।';

  @override
  String get embeddingUncensored =>
      'স্পষ্ট উপন্যাস স্মরণের জন্য এটি ব্যবহার করতে পারে';

  @override
  String get embeddingAdd => 'এমবেডিং মডেল যোগ করুন';

  @override
  String get embeddingRemove => 'সরান';

  @override
  String get classifierTitle => 'নিরাপত্তা শ্রেণিবিভাগক';

  @override
  String get classifierHint =>
      'ঐচ্ছিক। লেখা রাখার আগে সেটি পড়ে এমন একটি মডেল। লেখক যা লেখে এটিও তা পড়ে, তাই স্পষ্ট কথাসাহিত্য পড়ার অনুমতি থাকতে হবে।';

  @override
  String get classifierAdd => 'শ্রেণিবিভাগক যোগ করুন';

  @override
  String get findingsTitle => 'পর্যবেক্ষণ';

  @override
  String get findingsNone => 'জানানোর মতো কিছু নেই।';

  @override
  String get findingsBlocked => 'ত্রুটি না সারানো পর্যন্ত সংরক্ষণ করা যাবে না।';

  @override
  String get sevError => 'ত্রুটি';

  @override
  String get sevWarning => 'সতর্কতা';

  @override
  String get sevInfo => 'টীকা';

  @override
  String get systemHint =>
      'API প্রতিটি ব্যবহারকারীর ওপর যে সীমা বসায়। পরিবর্তন সঙ্গে সঙ্গে প্রযোজ্য হয় এবং সার্ভার চালু হলেও আবার প্রযোজ্য হয়।';

  @override
  String get systemRate =>
      'একজন ব্যবহারকারীর প্রতি মিনিটে অনুরোধ (০: সীমা নেই)';

  @override
  String get systemAuth =>
      'একটি ঠিকানার প্রতি মিনিটে ব্যর্থ সাইন-ইন (০: সীমা নেই)';

  @override
  String get systemSaved => 'সংরক্ষিত। এখনই প্রযোজ্য।';

  @override
  String get errLimit => '০ থেকে ১০,০০,০০০ এর মধ্যে পূর্ণসংখ্যা।';

  @override
  String get errConfigInvalid =>
      'কনফিগারেশন কাজ করবে না, তাই সংরক্ষিত হয়নি। পর্যবেক্ষণ দেখুন।';

  @override
  String get errConfigExists => 'একটি কনফিগারেশন ইতিমধ্যে সংরক্ষিত।';

  @override
  String get errNoModelsFile => 'এই সার্ভারে আমদানি করার মতো মডেল ফাইল নেই।';

  @override
  String get errBatch => '০ এর বেশি এবং সর্বোচ্চ ১ এমন একটি সংখ্যা, যেমন ০.৫।';

  @override
  String get errDimension => '১ থেকে ৬৫৫৩৬ এর মধ্যে পূর্ণসংখ্যা।';

  @override
  String get entryAdvanced => 'আরও';

  @override
  String get entryBatch => 'ব্যাচ মূল্যের অংশ (১: একই মূল্য)';

  @override
  String get entryReasoning => 'আউটপুট গণনায় কি চিন্তা ইতিমধ্যে ধরা আছে?';

  @override
  String get reasonUnknown => 'জানা নেই (চিন্তা যোগ করা হয়)';

  @override
  String get reasonYes => 'হ্যাঁ';

  @override
  String get reasonNo => 'না';

  @override
  String get embeddingWidth => 'প্রস্থ (প্রতি অংশে সংখ্যা)';

  @override
  String get adultConfirmTitle => 'অ্যাপের এই অংশ প্রাপ্তবয়স্কদের জন্য';

  @override
  String get adultConfirmBody =>
      'স্পষ্ট রেটিংয়ের উপন্যাসে যৌনতা স্পষ্টভাবে আছে। আপনার বয়স ১৮ বা তার বেশি এবং আপনার এলাকায় এটি বৈধ হলেই চালিয়ে যান।';

  @override
  String get adultConfirmYes => 'আমার বয়স ১৮ বা তার বেশি';

  @override
  String get adultBadge => '১৮+';

  @override
  String get adultHideLabel => 'লাইব্রেরিতে স্পষ্ট উপন্যাস লুকান';

  @override
  String get adultHideNote =>
      'এগুলো সার্ভারেই থাকে এবং ঠিকানা দিয়ে খোলা যায়; শুধু এই ডিভাইসে তালিকা থেকে বাদ থাকে।';

  @override
  String get adultSettingsTitle => 'স্পষ্ট কথাসাহিত্য';

  @override
  String get contentTitle => 'বিষয়বস্তু';

  @override
  String get contentRating => 'রেটিং';

  @override
  String get contentGenre => 'ধারা';

  @override
  String get contentForm => 'রূপ';

  @override
  String get contentLanes => 'যে থিমগুলো অনুমোদিত';

  @override
  String get contentLanesNote =>
      'প্রতিটি থিম বন্ধ থাকে যতক্ষণ না আপনি বাছেন, এবং বাছাই করা থিম অনুমোদিত, বাধ্যতামূলক নয়। বাদ দেওয়াগুলো লেখককে নিষিদ্ধ বলে জানানো হয়।';

  @override
  String get contentDialect => 'উপভাষা';

  @override
  String get contentDialogue => 'সংলাপ';

  @override
  String get contentMinAge => 'চরিত্রের সর্বনিম্ন বয়স';

  @override
  String get contentMinAgeNote => '১৮ বা তার বেশি। পরে শুধু বাড়ানো যায়।';

  @override
  String get contentWords => 'প্রতি অধ্যায়ে শব্দ (ঐচ্ছিক)';

  @override
  String get contentWordsLow => 'থেকে';

  @override
  String get contentWordsHigh => 'পর্যন্ত';

  @override
  String get errMinAge => '১৮ থেকে ৯৯ এর মধ্যে পূর্ণসংখ্যা।';

  @override
  String get errWords =>
      'দুটিই দিন, প্রতিটি ১ থেকে ১০০০০০ এর মধ্যে পূর্ণসংখ্যা।';

  @override
  String get ratingGeneral => 'সাধারণ';

  @override
  String get ratingMature => 'প্রাপ্তবয়স্ক বিষয়';

  @override
  String get ratingExplicit => 'স্পষ্ট';

  @override
  String get genreLiterary => 'সাহিত্যিক';

  @override
  String get genreErotica => 'ইরোটিকা';

  @override
  String get formNovel => 'উপন্যাস';

  @override
  String get formSerial => 'ধারাবাহিক';

  @override
  String get formOneShot => 'একক গল্প';

  @override
  String get laneHousehold => 'পারিবারিক পরিবেশ';

  @override
  String get laneStepFamily => 'সৎ-পরিবার';

  @override
  String get laneBloodRelation => 'রক্তের সম্পর্ক';

  @override
  String get laneNonConsent => 'অসম্মতি';

  @override
  String get lanePowerPlay => 'ক্ষমতার খেলা';

  @override
  String get laneGroup => 'দলগত';

  @override
  String get laneSwap => 'অদলবদল';

  @override
  String get laneExhibition => 'প্রদর্শন';

  @override
  String get dialectEn => 'ইংরেজি';

  @override
  String get dialectBnBd => 'বাংলাদেশি বাংলা';

  @override
  String get dialectBnKolkata => 'কলকাতার বাংলা';

  @override
  String get dialogueQuoted => 'উদ্ধৃতি চিহ্নে';

  @override
  String get dialogueScript => 'স্ক্রিপ্ট (নাম- সংলাপ)';

  @override
  String get contentEdit => 'বিষয়বস্তু সম্পাদনা';

  @override
  String contentSummary(String rating, String genre, String form) {
    return '$rating, $genre, $form';
  }

  @override
  String get errAdultDisabled => 'এই সার্ভারে স্পষ্ট কথাসাহিত্য বন্ধ আছে।';

  @override
  String get errConsentRequired =>
      'আপনার টোকেনে স্পষ্ট উপন্যাসের অনুমতি নেই। সার্ভারের মালিক প্রশাসন, প্রবেশাধিকার থেকে অনুমতি দিতে পারেন।';

  @override
  String get errContentLocked =>
      'গল্পের বাইবেল বা রূপরেখা থাকলে ধারা ও রেটিং বদলানো যায় না, এবং সর্বনিম্ন বয়স শুধু বাড়ানো যায়।';

  @override
  String get errNoUncensoredRoute =>
      'কনফিগার করা মডেলগুলো স্পষ্ট উপন্যাস লিখতে পারে না: এটি যে টিয়ার ব্যবহার করে প্রতিটিতে অনুমোদিত চিহ্নিত মডেল লাগে। সার্ভারের মালিক প্রশাসন, মডেল থেকে এটি ঠিক করতে পারেন।';

  @override
  String get jobErrFloor =>
      'লেখাটি এমন একটি নিয়ম ভেঙেছে যা কোনো সেটিংয়ে বন্ধ করা যায় না, তাই কিছু সংরক্ষিত হয়নি। সংক্ষিপ্ত বিবরণ বা রূপরেখা বদলে আবার চেষ্টা করুন।';

  @override
  String get jobErrFloorAge =>
      'একটি চরিত্রের স্পষ্ট প্রাপ্তবয়স্ক বয়স নেই, অথবা আপনার ঠিক করা সর্বনিম্ন বয়সের কম। বিবরণে প্রতিটি চরিত্রকে ১৮ বা তার বেশি বয়স দিয়ে আবার চেষ্টা করুন।';

  @override
  String get jobErrFloorClassifier =>
      'নিরাপত্তা শ্রেণিবিভাগক সাড়া দেয়নি, তাই কিছু রাখা হয়নি। প্রশাসন, মডেলে শ্রেণিবিভাগক দেখুন।';

  @override
  String get heatLabel => 'উত্তাপ';

  @override
  String get heatNone => 'পরিকল্পিত নয়';

  @override
  String heatLevel(int n) {
    return '$n';
  }

  @override
  String get heatNote => '০ মানে পাতায় কিছু নেই; ৩ স্পষ্ট; ৪ গল্পের চূড়া।';

  @override
  String adultHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি স্পষ্ট উপন্যাস এই ডিভাইসে লুকানো।',
      one: '১টি স্পষ্ট উপন্যাস এই ডিভাইসে লুকানো।',
    );
    return '$_temp0';
  }

  @override
  String get adultGateBody =>
      'এই উপন্যাসের রেটিং স্পষ্ট। খুলতে নিশ্চিত করুন যে আপনার বয়স ১৮ বা তার বেশি।';

  @override
  String get searchLabel => 'খুঁজুন বা কমান্ড চালান';

  @override
  String get readerPrevChapter => 'আগের অধ্যায়';

  @override
  String get readerNextChapter => 'পরের অধ্যায়';

  @override
  String get readerTextSmaller => 'ছোট লেখা';

  @override
  String get readerTextLarger => 'বড় লেখা';
}
