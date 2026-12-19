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

  Future<void> _checkUpdates() async {
    setState(() => _checking = true);
    final info = await OtaUpdateService.checkForUpdate();
    if (!mounted) return;
    setState(() => _checking = false);
    await OtaUpdateService.showUpdateModal(context, info);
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
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.wrongFor(context),
                  side: BorderSide(color: AppColors.wrongFor(context).withValues(alpha: 0.4)),
                ),
                onPressed: () async {
                  if (!state.isGuest) {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Sign Out?'),
                        content: const Text('Your synced progress stays safe on your account.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Sign Out'),
                          ),
                        ],
                      ),
                    );
                    if (confirm != true) return;
                  }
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
