import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Bump both of these with every release.
const String kAppVersion = '1.1.0';
const int kAppBuild = 3;

const String kManifestUrl =
    'https://raw.githubusercontent.com/vignesh-prep26/dayline/main/version.json';

class UpdateInfo {
  final String version;
  final int build;
  final String apkUrl;
  final String notes;
  final bool force;

  const UpdateInfo({
    required this.version,
    required this.build,
    required this.apkUrl,
    required this.notes,
    required this.force,
  });
}

Future<UpdateInfo?> checkForUpdate() async {
  if (kIsWeb) return null;
  try {
    final res = await http
        .get(Uri.parse(kManifestUrl))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) return null;
    final m = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final build = (m['buildNumber'] as num?)?.toInt() ?? 0;
    if (build <= kAppBuild) return null;
    return UpdateInfo(
      version: '${m['version'] ?? ''}',
      build: build,
      apkUrl: '${m['apkUrl'] ?? ''}',
      notes: '${m['releaseNotes'] ?? ''}',
      force: m['forceUpdate'] == true,
    );
  } catch (_) {
    return null;
  }
}
