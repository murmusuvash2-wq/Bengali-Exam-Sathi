import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/services/ota_update_service.dart';
import 'core/services/supabase_service.dart';
import 'core/theme/theme.dart';
import 'data/models/exam_models.dart';
import 'features/ai_sathi/ai_sathi_screen.dart';
import 'features/alerts/settings_screen.dart';
import 'features/alerts/wb_alerts_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_screen.dart';
import 'features/profile/profile_leaderboard_screen.dart';
import 'features/shared/widgets.dart';
import 'features/splash/splash_screen.dart';
import 'features/tests/revision_hub_screen.dart';
import 'features/tests/tests_hub_screen.dart';
import 'features/vault/descriptive_exam_screen.dart';
import 'features/vault/pattern_notes_screen.dart';
import 'features/vault/study_vault_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BengaliExamSathiApp());
}

class BengaliExamSathiApp extends StatelessWidget {
  const BengaliExamSathiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return MaterialApp(
          title: 'Bengali Exam Sathi',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: const _RootGate(),
        );
      },
    );
  }
}

class _RootGate extends StatefulWidget {
  const _RootGate();

  @override
  State<_RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<_RootGate> {
  bool _splashDone = false;

  @override
  Widget build(BuildContext context) {
    if (!_splashDone) {
      return SplashScreen(onReady: () => setState(() => _splashDone = true));
    }

    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        if (!AppState.instance.isLoggedIn) {
          return LoginScreen(onAuthenticated: () => setState(() {}));
        }
        return const _MainShell();
      },
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell();

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final pages = [
      HomeScreen(
        onSwitchTab: (i) => setState(() => _tab = i),
        onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      const TestsHubScreen(),
      const AiSathiScreen(),
      const StudyVaultScreen(),
      const ProfileLeaderboardScreen(),
    ];

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Scaffold(
          key: _scaffoldKey,
          drawer: _AppLeftDrawer(
            onSelectTab: (i) {
              Navigator.pop(context);
              setState(() => _tab = i);
            },
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeOutCubic,
            child: KeyedSubtree(
              key: ValueKey(_tab),
              child: pages[_tab],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) {
              HapticFeedback.selectionClick();
              setState(() => _tab = i);
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: state.tr('হোম', 'Home'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.quiz_outlined),
                selectedIcon: const Icon(Icons.quiz_rounded),
                label: state.tr('টেস্ট', 'Tests'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.school_outlined),
                selectedIcon: const Icon(Icons.school_rounded),
                label: state.tr('মেন্টর', 'Mentor'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.folder_special_outlined),
                selectedIcon: const Icon(Icons.folder_special_rounded),
                label: state.tr('ভল্ট', 'Vault'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.emoji_events_outlined),
                selectedIcon: const Icon(Icons.emoji_events_rounded),
                label: state.tr('র‍্যাংক', 'Rank'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AppLeftDrawer extends StatelessWidget {
  final ValueChanged<int> onSelectTab;

  const _AppLeftDrawer({required this.onSelectTab});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final preset = state.activePreset;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.indigoSoftTint,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const BrandLogoIcon(size: 46, radius: 12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bengali Exam Sathi',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppColors.bengalIndigo,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${state.userName} • ${state.userDistrict}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: AppColors.slateMuted,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Target Exam'),
              subtitle: Text(preset.titleEn),
              onTap: () => onSelectTab(1),
            ),
            ListTile(
              leading: const Icon(Icons.translate_rounded),
              title: const Text('Question Language'),
              subtitle: Text(
                state.language == StudyLanguage.en ? 'English' : 'বাংলা (Default)',
              ),
              trailing: const LanguageTogglePill(),
              onTap: state.toggleBnEn,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark Mode'),
              value: state.darkMode,
              onChanged: state.setDarkMode,
            ),
            ListTile(
              leading: const Icon(Icons.emoji_events_outlined),
              title: const Text('Weekly Report & Leaderboard'),
              subtitle: Text('${state.totalXp} XP • Grade ${state.weeklyGrade}'),
              onTap: () => onSelectTab(4),
            ),
            ListTile(
              leading: const Icon(Icons.bookmarks_outlined),
              title: const Text('Saved & Wrong Revision'),
              subtitle: Text(
                '${state.wrongQuestionIds.length} wrong • ${state.bookmarkedQuestionIds.length} saved',
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, smoothRoute(const RevisionHubScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.functions_rounded),
              title: const Text('Math Shortcuts & WB GK'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, smoothRoute(const PatternNotesScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_note_rounded),
              title: const Text('Descriptive Exam & Guide'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  smoothRoute(const DescriptiveExamScreen()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.notifications_none_rounded),
              title: const Text('WB Exam Job Alerts'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, smoothRoute(const WbAlertsScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.system_update_rounded),
              title: const Text('Check App Update'),
              onTap: () async {
                Navigator.pop(context);
                final info = await OtaUpdateService.checkForUpdate();
                if (context.mounted) {
                  await OtaUpdateService.showUpdateModal(context, info);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: const Text('All Settings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, smoothRoute(const SettingsScreen()));
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppColors.wrongCrimson),
              title: const Text(
                'Sign Out',
                style: TextStyle(color: AppColors.wrongCrimson),
              ),
              onTap: () async {
                Navigator.pop(context);
                await state.signOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}
