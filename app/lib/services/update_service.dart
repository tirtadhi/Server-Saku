import 'dart:convert';
import 'dart:io';

import 'app_version.dart';

/// Info rilis terbaru dari GitHub Releases.
class ReleaseInfo {
  const ReleaseInfo({
    required this.tag,
    required this.name,
    required this.body,
    required this.url,
  });

  final String tag;
  final String name;
  final String body;
  final String url;
}

class UpdateService {
  static const repo = 'kurohig24/Server-Saku';

  /// Versi aplikasi yang sedang berjalan. Selalu diisi dari `package_info`
  /// (pubspec.yaml `version`) lewat [loadVersion]; nilai default hanya fallback.
  static String currentVersion = '0.0.0';

  static const releasePage = 'https://github.com/$repo/releases/latest';

  /// Muat versi sebenarnya dari `pubspec.yaml`. Aman dipanggil sebelum update check.
  static Future<void> loadVersion() async {
    await AppVersion.load();
    if (AppVersion.version.isNotEmpty) currentVersion = AppVersion.version;
  }

  Future<ReleaseInfo?> latest() async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(
        'https://api.github.com/repos/$repo/releases/latest',
      ));
      request.headers
          .set('User-Agent', 'ServerSaku/$currentVersion (Android)');
      request.headers.set('Accept', 'application/vnd.github+json');
      final response = await request.close().timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final raw = await response.transform(utf8.decoder).join();
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final tag = (data['tag_name'] as String? ?? '').trim();
      if (tag.isEmpty) return null;
      return ReleaseInfo(
        tag: tag,
        name: (data['name'] as String? ?? tag).trim(),
        body: (data['body'] as String? ?? '').trim(),
        url: (data['html_url'] as String?) ?? releasePage,
      );
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  /// Bandingkan `v1.3.0` dengan versi saat ini berdasarkan angka saja.
  static bool isNewer(String tag) {
    final a = _numbers(tag);
    final b = _numbers(currentVersion);
    for (var i = 0; i < 3; i++) {
      if (a[i] > b[i]) return true;
      if (a[i] < b[i]) return false;
    }
    return false;
  }

  static List<int> _numbers(String value) {
    final parts = value
        .trim()
        .replaceFirst(RegExp(r'^v', caseSensitive: false), '')
        .split(RegExp(r'[.+-]'));
    return List<int>.generate(
      3,
      (i) => i < parts.length ? (int.tryParse(parts[i]) ?? 0) : 0,
    );
  }
}
