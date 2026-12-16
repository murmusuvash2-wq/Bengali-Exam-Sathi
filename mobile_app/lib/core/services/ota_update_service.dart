import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:in_app_update/in_app_update.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../config/app_config.dart';

class UpdateInfo {
  final String currentVersion;
  final String latestVersion;
  final String releaseNotes;
  final String? apkDownloadUrl;
  final bool hasUpdate;

  const UpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.releaseNotes,
    required this.apkDownloadUrl,
    required this.hasUpdate,
  });
}

/// Dual-flavor update service:
/// - `github` flavor checks GitHub Releases API and downloads + opens the signed APK.
/// - `playstore` flavor uses Google Play In-App Updates (100% Play policy compliant).
class OtaUpdateService {
  OtaUpdateService._();

  static Future<UpdateInfo> checkForUpdate() async {
    final pkg = await PackageInfo.fromPlatform();
    final current = pkg.version;

    if (AppConfig.isPlayStoreFlavor) {
      try {
        final info = await InAppUpdate.checkForUpdate();
        final available =
            info.updateAvailability == UpdateAvailability.updateAvailable;
        if (available && info.immediateUpdateAllowed) {
          await InAppUpdate.performImmediateUpdate();
        }
        return UpdateInfo(
          currentVersion: current,
          latestVersion: available ? 'New Play Store Update' : current,
          releaseNotes: available
              ? 'Update available directly via Google Play Store.'
              : 'You are on the latest Play Store release.',
          apkDownloadUrl: null,
          hasUpdate: available,
        );
      } catch (e) {
        debugPrint('Play In-App Update check skipped: $e');
        return UpdateInfo(
          currentVersion: current,
          latestVersion: current,
          releaseNotes: 'Play Store update check only works on Play installs.',
          apkDownloadUrl: null,
          hasUpdate: false,
        );
      }
    }

    // GitHub Releases API check for `github` APK flavor
    final uri = Uri.parse(
      'https://api.github.com/repos/${AppConfig.githubOwner}/${AppConfig.githubRepo}/releases/latest',
    );
    final res = await http.get(
      uri,
      headers: {'Accept': 'application/vnd.github+json'},
    );

    if (res.statusCode != 200) {
      return UpdateInfo(
        currentVersion: current,
        latestVersion: current,
        releaseNotes: 'No published GitHub release found yet.',
        apkDownloadUrl: null,
        hasUpdate: false,
      );
    }

    final json = jsonDecode(res.body) as Map<String, dynamic>;
    final rawTag = (json['tag_name'] as String? ?? current).replaceFirst('v', '');
    final notes = json['body'] as String? ?? 'Bug fixes & new WB mock sets.';
    final assets = (json['assets'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    String? apkUrl;
    for (final asset in assets) {
      final name = (asset['name'] as String? ?? '').toLowerCase();
      if (name.endsWith('.apk')) {
        apkUrl = asset['browser_download_url'] as String?;
        break;
      }
    }

    return UpdateInfo(
      currentVersion: current,
      latestVersion: rawTag,
      releaseNotes: notes,
      apkDownloadUrl: apkUrl,
      hasUpdate: _isNewerVersion(rawTag, current) && apkUrl != null,
    );
  }

  static Future<void> downloadAndInstallApk(
    String apkUrl, {
    void Function(double progress)? onProgress,
  }) async {
    if (!AppConfig.isGitHubFlavor) return;

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/bengali-exam-sathi-update.apk');

    final request = http.Request('GET', Uri.parse(apkUrl));
    final streamed = await request.send();
    final total = streamed.contentLength ?? 0;
    var received = 0;

    final sink = file.openWrite();
    await for (final chunk in streamed.stream) {
      sink.add(chunk);
      received += chunk.length;
      if (total > 0 && onProgress != null) {
        onProgress(received / total);
      }
    }
    await sink.close();

    await OpenFilex.open(file.path);
  }

  static bool _isNewerVersion(String candidate, String current) {
    final a = candidate.split('+').first.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final b = current.split('+').first.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    for (var i = 0; i < 3; i++) {
      final av = i < a.length ? a[i] : 0;
      final bv = i < b.length ? b[i] : 0;
      if (av > bv) return true;
      if (av < bv) return false;
    }
    return false;
  }
}
