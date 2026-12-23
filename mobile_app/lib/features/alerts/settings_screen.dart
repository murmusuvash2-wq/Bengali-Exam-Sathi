import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/services/focus_reminder_service.dart';
import '../../core/services/ota_update_service.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../shared/widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _checking = false;
  bool _deleting = false;

  Future<void> _checkUpdates() async {
    setState(() => _checking = true);
    final info = await OtaUpdateService.checkForUpdate();
    if (!mounted) return;
    setState(() => _checking = false);
    await OtaUpdateService.showUpdateModal(context, info);
  }

  Future<void> _confirmDeleteAccount(BuildContext context, AppState state) async {
    final isGuest = state.isGuest;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isGuest
              ? state.tr('গেস্ট ডেটা মুছবেন?', 'Reset Guest Data?')
              : state.tr('অ্যাকাউন্ট স্থায়ীভাবে মুছবেন?', 'Delete Account Permanently?'),
        ),
        content: Text(
          isGuest
              ? state.tr(
                  'এই ডিভাইসে সেভ থাকা মক টেস্ট ইতিহাস, XP ও বুকমার্ক মুছে যাবে।',
                  'This clears local mock history, XP, and bookmarks stored on this device.',
                )
              : state.tr(
                  'আপনার প্রোফাইল, মক টেস্ট স্কোর, বুকমার্ক এবং লগইন অ্যাকাউন্ট স্থায়ীভাবে মুছে যাবে। এটি আর ফেরত আনা যাবে না।',
                  'Your profile, mock test history, bookmarks, and login account will be permanently deleted and cannot be recovered.',
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(state.tr('বাতিল', 'Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.wrongCrimson,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              isGuest
                  ? state.tr('ডেটা মুছুন', 'Reset Data')
                  : state.tr('হ্যাঁ, মুছে দিন', 'Delete Forever'),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    final err = await state.deleteAccount();
    if (!mounted) return;
    setState(() => _deleting = false);

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete account: $err')),
      );
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  void initState() {
    super.initState();
    FocusReminderService.instance.init();
  }

  Future<void> _toggleAutoDnd(bool enable, AppState state) async {
    final focus = FocusReminderService.instance;
    if (enable) {
      final hasAccess = await focus.hasSystemDndAccess();
      if (!hasAccess) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              state.tr(
                'মক টেস্ট চলাকালীন DND চালু করতে অনুগ্রহ করে "Do Not Disturb" অনুমতি দিন।',
                'Allow "Do Not Disturb" access in Android Settings to silence alerts during mocks.',
              ),
            ),
          ),
        );
        await focus.openSystemDndSettings();
      }
    }
    await focus.setAutoDndInMock(enable);
  }

  Future<void> _pickReminderTime(AppState state) async {
    final focus = FocusReminderService.instance;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: focus.reminderHour,
        minute: focus.reminderMinute,
      ),
    );
    if (picked == null) return;
    await focus.setDailyReminder(
      enabled: true,
      hour: picked.hour,
      minute: picked.minute,
      title: state.tr(
        'Bengali Exam Sathi — দৈনিক অনুশীলনের সময়',
        'Bengali Exam Sathi — Daily Study Reminder',
      ),
      body: state.tr(
        'আজকের ২০টি প্রশ্নের অনুশীলন শেষ করে আপনার স্ট্রিক ধরে রাখুন!',
        'Complete today\'s 20-Q practice target and keep your streak alive!',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final focus = FocusReminderService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([state, focus]),
      builder: (context, _) {
        final isEn = state.language == StudyLanguage.en;
        return Scaffold(
          appBar: AppBar(
            title: Text(state.tr('সেটিংস ও আপডেট', 'Settings & Updates')),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text(
                        state.tr('ডার্ক মোড (নাইট স্টাডি)', 'Dark Mode (Night Study)'),
                      ),
                      subtitle: Text(
                        state.tr('চোখের আরামের জন্য ডার্ক থিম', 'Calm low-glare slate theme'),
                      ),
                      value: state.darkMode,
                      onChanged: state.setDarkMode,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: Text(state.tr('প্রশ্নের মাধ্যম', 'Question Language')),
                      subtitle: Text(
                        isEn ? 'English (Toggle anytime)' : 'বাংলা (যেকোনো সময় বদলান)',
                      ),
                      trailing: SegmentedButton<StudyLanguage>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: StudyLanguage.bn, label: Text('বাং')),
                          ButtonSegment(value: StudyLanguage.en, label: Text('EN')),
                        ],
                        selected: {isEn ? StudyLanguage.en : StudyLanguage.bn},
                        onSelectionChanged: (sel) {
                          if (sel.isNotEmpty) state.setLanguage(sel.first);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.fullscreen_rounded),
                      title: Text(
                        state.tr(
                          'পরীক্ষায় ফোকাস লক মোড',
                          'In-App Exam Focus Lock',
                        ),
                      ),
                      subtitle: Text(
                        state.tr(
                          'টাইমড মক টেস্টে স্টেটাস ও নেভিগেশন বার লুকিয়ে রাখে',
                          'Hides Android system bars during timed mock tests',
                        ),
                      ),
                      value: focus.inAppFocusLock,
                      onChanged: (v) => focus.setInAppFocusLock(v),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.do_not_disturb_on_outlined),
                      title: Text(
                        state.tr(
                          'মক টেস্টে অটো DND মোড',
                          'Auto DND During Mock Tests',
                        ),
                      ),
                      subtitle: Text(
                        state.tr(
                          'টাইমড পরীক্ষা চলাকালীন ফোন নোটিফিকেশন মিউট করে',
                          'Silences incoming notifications until you pause or submit',
                        ),
                      ),
                      value: focus.autoDndInMock,
                      onChanged: (v) => _toggleAutoDnd(v, state),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_active_outlined),
                      title: Text(
                        state.tr(
                          'দৈনিক স্টাডি রিমাইন্ডার',
                          'Daily Study Reminder',
                        ),
                      ),
                      subtitle: Text(
                        state.tr(
                          'প্রতিদিন নির্ধারিত সময়ে অনুশীলনের মনে করিয়ে দেবে',
                          'Daily notification reminder to protect your study streak',
                        ),
                      ),
                      value: focus.reminderEnabled,
                      onChanged: (v) => focus.setDailyReminder(
                        enabled: v,
                        title: state.tr(
                          'Bengali Exam Sathi — দৈনিক অনুশীলনের সময়',
                          'Bengali Exam Sathi — Daily Study Reminder',
                        ),
                        body: state.tr(
                          'আজকের ২০টি প্রশ্নের অনুশীলন শেষ করে আপনার স্ট্রিক ধরে রাখুন!',
                          'Complete today\'s 20-Q practice target and keep your streak alive!',
                        ),
                      ),
                    ),
                    if (focus.reminderEnabled) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.schedule_rounded),
                        title: Text(
                          state.tr('রিমাইন্ডার সময়', 'Reminder Time'),
                        ),
                        subtitle: Text(focus.formattedReminderTime),
                        trailing: const Icon(Icons.edit_outlined, size: 18),
                        onTap: () => _pickReminderTime(state),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.system_update_rounded),
                      title: Text(
                        AppConfig.isGitHubFlavor
                            ? state.tr('অ্যাপ আপডেট চেক করুন', 'Check GitHub App Update')
                            : state.tr('Play Store আপডেট চেক', 'Check Play Store Update'),
                      ),
                      subtitle: Text(
                        AppConfig.isGitHubFlavor
                            ? state.tr(
                                'GitHub Releases থেকে সর্বশেষ APK সিঙ্ক করে',
                                'Syncs latest signed APK from GitHub Releases',
                              )
                            : state.tr(
                                'Google Play ইন-অ্যাপ আপডেট',
                                'Uses Google Play In-App Updates',
                              ),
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
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: Text(
                        state.tr('প্রাইভেসি পলিসি ও শর্তাবলি', 'Privacy Policy & Terms'),
                      ),
                      subtitle: Text(
                        state.tr(
                          'আপনার ডেটা ও নিরাপত্তা নীতি দেখুন',
                          'How we protect and handle your exam data',
                        ),
                      ),
                      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                      onTap: () => openPrivacyPolicy(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryFor(context),
                  side: BorderSide(color: AppColors.borderFor(context)),
                ),
                onPressed: _deleting
                    ? null
                    : () async {
                        if (!state.isGuest) {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(state.tr('লগআউট করবেন?', 'Sign Out?')),
                              content: Text(
                                state.tr(
                                  'আপনার সিঙ্ক করা প্রগতি অ্যাকাউন্টে নিরাপদ থাকবে।',
                                  'Your synced progress stays safe on your account.',
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: Text(state.tr('না', 'Cancel')),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: Text(state.tr('লগআউট', 'Sign Out')),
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
                label: Text(
                  state.isGuest
                      ? state.tr('Google / Email দিয়ে লগইন করুন', 'Sign In with Google / Email')
                      : state.tr('লগআউট / অ্যাকাউন্ট বদলান', 'Sign Out / Switch Account'),
                ),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.wrongFor(context),
                ),
                onPressed: _deleting ? null : () => _confirmDeleteAccount(context, state),
                icon: _deleting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.delete_forever_outlined),
                label: Text(
                  state.isGuest
                      ? state.tr('লোকাল গেস্ট ডেটা মুছুন', 'Reset Local Guest Data')
                      : state.tr('অ্যাকাউন্ট স্থায়ীভাবে মুছুন', 'Delete Account'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
