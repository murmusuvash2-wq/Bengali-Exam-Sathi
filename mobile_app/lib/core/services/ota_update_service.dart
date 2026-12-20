import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:in_app_update/in_app_update.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import '../theme/theme.dart';
import 'supabase_service.dart';

class UpdateInfo {
  final String currentVersion;
  final String latestVersion;
  final String releaseNotes;
  final String? apkDownloadUrl;
  final bool hasUpdate;
  final bool forceUpdate;

  const UpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.releaseNotes,
    required this.apkDownloadUrl,
    required this.hasUpdate,
    this.forceUpdate = false,
  });
}

/// Dual-flavor update service:
/// - `github` flavor checks GitHub Releases API (+ optional Supabase force_update flag) and downloads + opens the signed APK.
/// - `playstore` flavor uses Google Play In-App Updates (100% Play policy compliant).
class OtaUpdateService {
  OtaUpdateService._();

  static Future<UpdateInfo> checkForUpdate() async {
    final pkg = await PackageInfo.fromPlatform();
    final current = pkg.version;
    final buildCode = int.tryParse(pkg.buildNumber) ?? 1;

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

    bool forceFromSupabase = false;
    if (AppConfig.hasSupabase) {
      try {
        final rows = await Supabase.instance.client
            .from('app_releases')
            .select()
            .eq('channel', 'github')
            .order('version_code', ascending: false)
            .limit(1);
        if (rows.isNotEmpty) {
          final minCode = (rows.first['min_supported_code'] as num?)?.toInt() ?? 1;
          final isForced = rows.first['force_update'] as bool? ?? false;
          if (isForced || buildCode < minCode) {
            forceFromSupabase = true;
          }
        }
      } catch (_) {}
    }

    // GitHub Releases API check for `github` APK flavor
    final uri = Uri.parse(
      'https://api.github.com/repos/${AppConfig.githubOwner}/${AppConfig.githubRepo}/releases/latest',
    );
    try {
      final res = await http
          .get(
            uri,
            headers: {'Accept': 'application/vnd.github+json'},
          )
          .timeout(const Duration(seconds: 12));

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
        forceUpdate: forceFromSupabase,
      );
    } catch (_) {
      return UpdateInfo(
        currentVersion: current,
        latestVersion: current,
        releaseNotes: 'Unable to check updates while offline.',
        apkDownloadUrl: null,
        hasUpdate: false,
      );
    }
  }

  /// Checks once per session on startup and opens an interactive in-app update sheet if a newer version exists.
  static Future<void> checkOnStartup(BuildContext context) async {
    if (AppState.instance.checkedUpdateThisSession) return;
    AppState.instance.markUpdateChecked();

    final info = await checkForUpdate();
    if (!info.hasUpdate || !context.mounted) return;
    await showUpdateModal(context, info);
  }

  static Future<void> showUpdateModal(BuildContext context, UpdateInfo info) {
    double? progress;
    bool downloading = false;
    String? errorMsg;

    return showModalBottomSheet<void>(
      context: context,
      isDismissible: !info.forceUpdate,
      enableDrag: !info.forceUpdate,
      showDragHandle: !info.forceUpdate,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    info.hasUpdate
                        ? 'Update Available (v${info.latestVersion})'
                        : 'App is Up to Date',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Installed: v${info.currentVersion} (${AppConfig.distributionFlavor})',
                    style: AppTheme.monoStyle(
                      size: 12.5,
                      color: AppColors.slateMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(info.releaseNotes, maxLines: 5, overflow: TextOverflow.ellipsis),
                  if (downloading) ...[
                    const SizedBox(height: 14),
                    LinearProgressIndicator(value: progress),
                    const SizedBox(height: 6),
                    Text(
                      progress != null
                          ? 'Downloading APK ${(progress! * 100).toStringAsFixed(0)}%...'
                          : 'Preparing download...',
                      style: AppTheme.monoStyle(size: 12, color: AppColors.bengalIndigo),
                    ),
                  ],
                  if (errorMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorMsg!,
                      style: const TextStyle(color: AppColors.wrongCrimson, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (info.hasUpdate && info.apkDownloadUrl != null)
                    Row(
                      children: [
                        if (!info.forceUpdate && !downloading) ...[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Later'),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: downloading
                                ? null
                                : () async {
                                    setModalState(() {
                                      downloading = true;
                                      errorMsg = null;
                                    });
                                    try {
                                      await downloadAndInstallApk(
                                        info.apkDownloadUrl!,
                                        onProgress: (p) {
                                          if (ctx.mounted) {
                                            setModalState(() => progress = p);
                                          }
                                        },
                                      );
                                      if (ctx.mounted && !info.forceUpdate) {
                                        Navigator.pop(ctx);
                                      }
                                    } catch (e) {
                                      if (ctx.mounted) {
                                        setModalState(() {
                                          downloading = false;
                                          errorMsg = 'Download failed: $e';
                                        });
                                      }
                                    }
                                  },
                            icon: const Icon(Icons.system_update_alt_rounded),
                            label: Text(downloading ? 'Downloading...' : 'Update Now'),
                          ),
                        ),
                      ],
                    )
                  else
                    OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Close'),
                    ),
                ],
              ),
              ),
            );
          },
        );
      },
    );
  }

  static bool _isTrustedApkUrl(String apkUrl) {
    final uri = Uri.tryParse(apkUrl);
    if (uri == null || uri.scheme != 'https') return false;
    final host = uri.host.toLowerCase();
    return host == 'github.com' ||
        host.endsWith('.github.com') ||
        host == 'githubusercontent.com' ||
        host.endsWith('.githubusercontent.com');
  }

  static Future<void> downloadAndInstallApk(
    String apkUrl, {
    void Function(double progress)? onProgress,
  }) async {
    if (!AppConfig.isGitHubFlavor) return;
    if (!_isTrustedApkUrl(apkUrl)) {
      throw StateError('Blocked untrusted APK download host.');
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/bengali-exam-sathi-update.apk');

    final request = http.Request('GET', Uri.parse(apkUrl));
    final streamed = await request.send().timeout(const Duration(seconds: 25));
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      throw HttpException(
        'Update download failed (HTTP ${streamed.statusCode}).',
      );
    }
    final total = streamed.contentLength ?? 0;
    var received = 0;

    final sink = file.openWrite();
    try {
      await for (final chunk in streamed.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0 && onProgress != null) {
          onProgress(received / total);
        }
      }
      await sink.flush();
    } finally {
      await sink.close();
    }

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
