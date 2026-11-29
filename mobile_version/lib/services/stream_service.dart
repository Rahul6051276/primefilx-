  static Future loadProviders({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedProviders.isNotEmpty) {
      return _cachedProviders;
    }

    final List combined = [];

    final directXtream = await AppSettingsService.getDirectXtream();
    if ((directXtream['url'] ?? '').isNotEmpty &&
        (directXtream['username'] ?? '').isNotEmpty &&
        (directXtream['password'] ?? '').isNotEmpty) {
      combined.add({
        'name': 'Xtream IPTV (Direct)',
        'type': 'xtream',
        'xc_host': directXtream['url'],
        'xc_username': directXtream['username'],
        'xc_password': directXtream['password'],
      });
    }

    final directStalkers = await AppSettingsService.getDirectStalkers();
    if (directStalkers is List) {
      for (int i = 0; i < directStalkers.length; i++) {
        final st = directStalkers[i];
        if (st is! Map) continue;
        final stUrl = (st['url'] ?? '').toString().trim();
        final stMac = (st['mac'] ?? '').toString().trim();
        if (stUrl.isNotEmpty && stMac.isNotEmpty) {
          combined.add({
            'name': 'Stalker #${i + 1}',
            'type': 'stalker',
            'portal_url': stUrl,
            'mac': stMac,
            'device_id1': (st['device_id1'] ?? '').toString(),
            'device_id2': (st['device_id2'] ?? '').toString(),
          });
        }
      }
    }

    final gistUrl = await AppSettingsService.getGistUrl();
    if (gistUrl.isNotEmpty) {
      try {
        final sep = gistUrl.contains('?') ? '&' : '?';
        final uri =
            Uri.parse('$gistUrl${sep}t=${DateTime.now().millisecondsSinceEpoch}');
        final res = await http.get(uri).timeout(const Duration(seconds: 12));
        if (res.statusCode == 200) {
          final decoded = json.decode(res.body);
          List rawList = [];
          if (decoded is List) {
            rawList = decoded;
          } else if (decoded is Map) {
            rawList =
                (decoded['active_providers'] ?? decoded['providers'] ?? []) as List;
          }

          for (final e in rawList) {
            if (e is Map) {
              combined.add(Map<String, dynamic>.from(e));
            }
          }
        }
      } catch (_) {}
    }

    _cachedProviders = combined;
    return _cachedProviders;
  }