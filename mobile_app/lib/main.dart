import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/services/ota_update_service.dart';
import 'core/services/supabase_service.dart';
import 'core/theme/theme.dart';
import 'data/models/exam_models.dart';
import 'features/admin/in_app_admin_screen.dart';
import 'features/ai_sathi/ai_sathi_screen.dart';
import 'features/alerts/settings_screen.dart';
import 'features/alerts/wb_alerts_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/profile_setup_screen.dart';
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
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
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
        final isDark = state.darkMode;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
            systemNavigationBarColor:
                isDark ? AppColors.darkCanvas : AppColors.purePaper,
            systemNavigationBarDividerColor:
                isDark ? AppColors.darkBorder : AppColors.whisperHairline,
            systemNavigationBarIconBrightness:
                isDark ? Brightness.light : Brightness.dark,
            systemNavigationBarContrastEnforced: true,
          ),
          child: MaterialApp(
            title: 'Bengali Exam Sathi',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            home: const _RootGate(),
            onUnknownRoute: (_) =>
                MaterialPageRoute<void>(builder: (_) => const _RootGate()),
          ),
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
        final state = AppState.instance;
        if (!state.isLoggedIn) {
          return LoginScreen(onAuthenticated: () => setState(() {}));
        }
        if (state.needsProfileSetup) {
          return ProfileSetupScreen(onCompleted: () => setState(() {}));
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
            duration: (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
                ? Duration.zero
                : const Duration(milliseconds: 160),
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
                label: state.tr('স্টাডি হাব', 'Study Hub'),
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
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => onSelectTab(4),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.indigoTintFor(context),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const BrandLogoIcon(size: 44, radius: 12),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: AppColors.primaryFor(context),
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${state.userDistrict} • ${state.tr(preset.titleBn, preset.titleEn)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: AppColors.mutedFor(context),
                                ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                state.tr('স্টাডি টুলস', 'STUDY TOOLS'),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      letterSpacing: 0.7,
                      color: AppColors.mutedFor(context),
                    ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.bookmarks_outlined),
              title: Text(state.tr('রিভিশন ও ভুল প্রশ্ন', 'Saved & Wrong Revision')),
              subtitle: Text(
                state.tr(
                  '${state.wrongQuestionIds.length}টি ভুল • ${state.bookmarkedQuestionIds.length}টি সেভড',
                  '${state.wrongQuestionIds.length} wrong • ${state.bookmarkedQuestionIds.length} saved',
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, smoothRoute(const RevisionHubScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.functions_rounded),
              title: Text(state.tr('গণিত শর্টকাট ও জিকে', 'Math Shortcuts & WB GK')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, smoothRoute(const PatternNotesScreen()));
              },
            ),
            if (state.activeExamHasDescriptive)
              ListTile(
                leading: const Icon(Icons.edit_note_rounded),
                title: Text(state.tr('বর্ণনামূলক মেনস', 'Descriptive Mains')),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    smoothRoute(const DescriptiveExamScreen()),
                  );
                },
              ),
            ListTile(
              leading: const Icon(Icons.analytics_outlined),
              title: Text(state.tr('বিগত বছরের কাটঅফ', 'WB Cutoff Archive')),
              onTap: () {
                Navigator.pop(context);
                showCutoffArchiveSheet(
                  context,
                  focusExamSlug: state.selectedExamSlug,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_none_rounded),
              title: Text(state.tr('চাকরির বিজ্ঞপ্তি', 'WB Exam Job Alerts')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, smoothRoute(const WbAlertsScreen()));
              },
            ),
            if (state.isAdmin) ...[
              const SizedBox(height: 8),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                tileColor: AppColors.indigoTintFor(context),
                leading: Icon(
                  Icons.admin_panel_settings_rounded,
                  color: AppColors.primaryFor(context),
                ),
                title: Text(state.tr('অ্যাডমিন স্টুডিও', 'Admin Studio')),
                subtitle: Text(
                  state.tr(
                    'প্রশ্ন, রিপোর্ট ও বিজ্ঞপ্তি',
                    'Questions, reports & alerts',
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    smoothRoute(const InAppAdminScreen()),
                  );
                },
              ),
            ],
            const SizedBox(height: 12),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: Text(state.tr('সেটিংস, ফোকাস ও আপডেট', 'Settings, Focus & Updates')),
              subtitle: Text(
                state.tr(
                  'ভাষা, DND, রিমাইন্ডার ও OTA',
                  'Language, DND, Reminders & OTA',
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, smoothRoute(const SettingsScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.logout_rounded, color: AppColors.wrongFor(context)),
              title: Text(
                state.tr('লগ আউট', 'Sign Out'),
                style: TextStyle(color: AppColors.wrongFor(context)),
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
