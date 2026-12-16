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
}
