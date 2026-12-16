import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/services/ota_update_service.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _checking = false;
  double? _downloadProgress;

  Future<void> _checkUpdates() async {
    setState(() => _checking = true);
    final info = await OtaUpdateService.checkForUpdate();
    if (!mounted) return;
    setState(() => _checking = false);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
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
              const SizedBox(height: 8),
              Text(
                'Installed: v${info.currentVersion} (${AppConfig.distributionFlavor})',
                style: AppTheme.monoStyle(size: 12.5, color: AppColors.slateMuted),
              ),
              const SizedBox(height: 10),
              Text(info.releaseNotes),
              if (_downloadProgress != null) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(value: _downloadProgress),
              ],
              const SizedBox(height: 16),
              if (info.hasUpdate && info.apkDownloadUrl != null)
                ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await OtaUpdateService.downloadAndInstallApk(
                      info.apkDownloadUrl!,
                      onProgress: (p) {
                        if (mounted) setState(() => _downloadProgress = p);
                      },
                    );
                  },
                  icon: const Icon(Icons.system_update_alt_rounded),
                  label: const Text('Download & Install GitHub APK'),
                )
              else
                OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Settings & Updates')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Dark Mode (Night Study)'),
                      subtitle: const Text('Calm low-glare slate theme'),
                      value: state.darkMode,
                      onChanged: state.setDarkMode,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Question Language'),
                      subtitle: Text(
                        state.language == StudyLanguage.both
                            ? 'Bilingual (বাংলা + English)'
                            : state.language == StudyLanguage.bn
                                ? 'Bengali Only'
                                : 'English Only',
                      ),
                      trailing: DropdownButton<StudyLanguage>(
                        value: state.language,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(
                            value: StudyLanguage.both,
                            child: Text('বাং + EN'),
                          ),
                          DropdownMenuItem(
                            value: StudyLanguage.bn,
                            child: Text('বাংলা'),
                          ),
                          DropdownMenuItem(
                            value: StudyLanguage.en,
                            child: Text('English'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) state.setLanguage(v);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.system_update_rounded),
                  title: Text(
                    AppConfig.isGitHubFlavor
                        ? 'Check GitHub App Update'
                        : 'Check Play Store Update',
                  ),
                  subtitle: Text(
                    AppConfig.isGitHubFlavor
                        ? 'Syncs latest signed APK from GitHub Releases'
                        : 'Uses Google Play In-App Updates',
                  ),
                  trailing: _checking
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: _checking ? null : _checkUpdates,
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () async {
                  await state.signOut();
                  if (context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign Out / Switch Account'),
              ),
            ],
          ),
        );
      },
    );
  }
}
