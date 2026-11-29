import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsService {
  static const String _gistUrlKey = 'primeflix_gist_raw_url';
  static const String _tmdbKeyPref = 'primeflix_tmdb_api_key';
  static const String _seekSecKey = 'primeflix_seek_seconds';

  // Direct Xtream IPTV Keys
  static const String _xtreamUrlKey = 'primeflix_direct_xtream_url';
  static const String _xtreamUserKey = 'primeflix_direct_xtream_user';
  static const String _xtreamPassKey = 'primeflix_direct_xtream_pass';

  // Legacy Single Stalker Keys (auto-migrated)
  static const String _stalkerUrlKey = 'primeflix_direct_stalker_url';
  static const String _stalkerMacKey = 'primeflix_direct_stalker_mac';
  static const String _stalkerDev1Key = 'primeflix_direct_stalker_dev1';
  static const String _stalkerDev2Key = 'primeflix_direct_stalker_dev2';

  // Multi Stalker List Key
  static const String _stalkerListKey = 'primeflix_direct_stalker_list';

  static const String _envTmdbKey = String.fromEnvironment(
    'TMDB_API_KEY',
    defaultValue: '',
  );
  static const String _envGistUrl = String.fromEnvironment(
    'GIST_RAW_URL',
    defaultValue: '',
  );

  static Future getGistUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = (prefs.getString(_gistUrlKey) ?? '').trim();
    if (saved.isNotEmpty) return saved;
    return _envGistUrl.trim();
  }

  static Future setGistUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_gistUrlKey, url.trim());
  }

  static Future getTmdbApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = (prefs.getString(_tmdbKeyPref) ?? '').trim();
    if (saved.isNotEmpty) return saved;
    return _envTmdbKey.trim();
  }

  static Future setTmdbApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tmdbKeyPref, apiKey.trim());
  }

  static Future getSeekSeconds() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getInt(_seekSecKey) ?? 15).clamp(5, 60);
  }

  static Future setSeekSeconds(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_seekSecKey, seconds.clamp(5, 60));
  }

  // Direct Xtream IPTV Getters & Setters
  static Future getDirectXtream() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'url': (prefs.getString(_xtreamUrlKey) ?? '').trim(),
      'username': (prefs.getString(_xtreamUserKey) ?? '').trim(),
      'password': (prefs.getString(_xtreamPassKey) ?? '').trim(),
    };
  }

  static Future setDirectXtream({
    required String url,
    required String username,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_xtreamUrlKey, url.trim());
    await prefs.setString(_xtreamUserKey, username.trim());
    await prefs.setString(_xtreamPassKey, password.trim());
  }

  // Multi Stalker Portals Getters & Setters
  static Future getDirectStalkers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = (prefs.getString(_stalkerListKey) ?? '').trim();

    if (raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final List items = [];
          for (final e in decoded) {
            if (e is Map) {
              items.add({
                'name': (e['name'] ?? '').toString().trim(),
                'url': (e['url'] ?? '').toString().trim(),
                'mac': (e['mac'] ?? '').toString().trim().toUpperCase(),
                'device_id1': (e['device_id1'] ?? '').toString().trim(),
                'device_id2': (e['device_id2'] ?? '').toString().trim(),
              });
            }
          }
          return items;
        }
      } catch (_) {}
    }

    // Purane single stalker data ko auto-import karein
    final legacyUrl = (prefs.getString(_stalkerUrlKey) ?? '').trim();
    final legacyMac = (prefs.getString(_stalkerMacKey) ?? '').trim().toUpperCase();
    final legacyDev1 = (prefs.getString(_stalkerDev1Key) ?? '').trim();
    final legacyDev2 = (prefs.getString(_stalkerDev2Key) ?? '').trim();

    if (legacyUrl.isNotEmpty || legacyMac.isNotEmpty) {
      return [
        {
          'name': 'Stalker 1',
          'url': legacyUrl,
          'mac': legacyMac,
          'device_id1': legacyDev1,
          'device_id2': legacyDev2,
        }
      ];
    }

    return [];
  }

  static Future setDirectStalkers(List portals) async {
    final prefs = await SharedPreferences.getInstance();
    final List cleaned = [];

    for (int i = 0; i < portals.length; i++) {
      final p = portals[i];
      if (p is! Map) continue;
      final url = (p['url'] ?? '').toString().trim();
      final mac = (p['mac'] ?? '').toString().trim().toUpperCase();
      final dev1 = (p['device_id1'] ?? '').toString().trim();
      final dev2 = (p['device_id2'] ?? '').toString().trim();
      if (url.isEmpty && mac.isEmpty) continue;

      final customName = (p['name'] ?? '').toString().trim();
      cleaned.add({
        'name': customName.isNotEmpty ? customName : 'Stalker ${cleaned.length + 1}',
        'url': url,
        'mac': mac,
        'device_id1': dev1,
        'device_id2': dev2,
      });
    }

    await prefs.setString(_stalkerListKey, jsonEncode(cleaned));
    await prefs.remove(_stalkerUrlKey);
    await prefs.remove(_stalkerMacKey);
    await prefs.remove(_stalkerDev1Key);
    await prefs.remove(_stalkerDev2Key);
  }
}