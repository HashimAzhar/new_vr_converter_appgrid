import 'package:firebase_analytics/firebase_analytics.dart';

/// Firebase Analytics helpers. Events fail silently if Analytics is unavailable.
class AppAnalytics {
  AppAnalytics._();

  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  static Future<void> _log(String name, [Map<String, Object>? parameters]) async {
    try {
      await _analytics.logEvent(name: name, parameters: parameters);
    } catch (_) {}
  }

  static Future<void> photoLibraryClick() => _log('PhotoLibrary_click');

  static Future<void> videoLibraryClick() => _log('VideoLibrary_click');

  static Future<void> playlistClick() => _log('Playlist_click');

  static Future<void> downloadClick() => _log('Download_click');

  static Future<void> enterUrlClick() => _log('enter_url_click');

  static Future<void> createPlaylistClick() => _log('create_playlist_click');

  static Future<void> playlistDeleteClick() => _log('Playlist_delete_click');

  /// Per-ad event: `{sanitizedName}_clicked` (Firebase event name rules, max 40 chars).
  static Future<void> customAdDownloadNowClick(String? adName) async {
    await _log(_customAdDownloadEventName(adName));
  }

  static String _customAdDownloadEventName(String? name) {
    final trimmed = name?.trim();
    String slug;
    if (trimmed == null || trimmed.isEmpty) {
      slug = 'custom_ad';
    } else {
      slug = trimmed.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
      slug = slug.replaceAll(RegExp(r'_+'), '_');
      if (slug.isEmpty) slug = 'custom_ad';
    }
    if (!RegExp(r'^[a-zA-Z]').hasMatch(slug)) {
      slug = 'ad_$slug';
    }
    const suffix = '_clicked';
    const maxLen = 40;
    if (slug.length + suffix.length > maxLen) {
      final keep = maxLen - suffix.length;
      slug = slug.substring(0, keep > 0 ? keep : 1);
    }
    return '$slug$suffix';
  }
}
