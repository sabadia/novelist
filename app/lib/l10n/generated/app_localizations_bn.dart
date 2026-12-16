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
}
