import 'package:novelist_app/features/auth/server_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _profilesKey = 'servers.profiles';
const _activeKey = 'servers.active';

/// The saved servers and which one is in use. Addresses and names only.
class ProfilesRepository {
  ProfilesRepository(this._prefs);

  final SharedPreferences _prefs;

  List<ServerProfile> all() =>
      List.of(decodeProfiles(_prefs.getString(_profilesKey)));

  ServerProfile? active() {
    final id = _prefs.getString(_activeKey);
    for (final profile in all()) {
      if (profile.id == id) return profile;
    }
    return null;
  }

  Future<void> save(ServerProfile profile) async {
    final profiles = all();
    final index = profiles.indexWhere((p) => p.id == profile.id);
    if (index < 0) {
      profiles.add(profile);
    } else {
      profiles[index] = profile;
    }
    await _prefs.setString(_profilesKey, encodeProfiles(profiles));
  }

  Future<void> setActive(String? id) async {
    if (id == null) {
      await _prefs.remove(_activeKey);
    } else {
      await _prefs.setString(_activeKey, id);
    }
  }

  Future<void> remove(String id) async {
    final remaining = [
      for (final p in all())
        if (p.id != id) p,
    ];
    await _prefs.setString(_profilesKey, encodeProfiles(remaining));
    if (_prefs.getString(_activeKey) == id) await _prefs.remove(_activeKey);
  }
}
