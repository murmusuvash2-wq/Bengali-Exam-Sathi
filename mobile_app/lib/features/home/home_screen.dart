import 'package:flutter/material.dart';
import '../../core/services/ota_update_service.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../alerts/wb_alerts_screen.dart';
import '../profile/profile_leaderboard_screen.dart';
import '../shared/widgets.dart';
import '../tests/live_test_screen.dart';
import '../vault/descriptive_exam_screen.dart';
import '../vault/pattern_notes_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onSwitchTab;
  final VoidCallback onOpenDrawer;

  const HomeScreen({
    super.key,
    required this.onSwitchTab,
    required this.onOpenDrawer,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) OtaUpdateService.checkOnStartup(context);
    });
  }

  IconData _iconForExam(String slug) {
    switch (slug) {
      case 'wbcs-prelims':
        return Icons.account_balance_outlined;
      case 'wbp-constable':
        return Icons.local_police_outlined;
      case 'wbpsc-food-si':
        return Icons.restaurant_outlined;
      case 'wb-primary-tet':
        return Icons.school_outlined;
      case 'wbpsc-clerkship':
        return Icons.assignment_outlined;
      case 'anm-gnm':
        return Icons.medical_services_outlined;
      default:
        return Icons.map_outlined;
    }
  }

  void _openExamPicker() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(
              'Select Target WB Govt Exam',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ...AppState.instance.exams.map((preset) {
              final selected = preset.slug == AppState.instance.selectedExamSlug;
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                selected: selected,
                leading: Icon(_iconForExam(preset.slug)),
                title: Text('${preset.titleEn} (${preset.titleBn})'),
                subtitle: Text(
                  '${preset.conductingBody} • ${preset.totalQuestions} Qs • ${preset.negativeMarks > 0 ? '-${preset.negativeMarks} Neg' : 'No Neg'}',
                ),
                trailing: selected ? const Icon(Icons.check_circle) : null,
                onTap: () {
                  AppState.instance.setSelectedExam(preset.slug);
                  Navigator.pop(ctx);
                },
              );
            }),
          ],
        );
      },
    );
  }

  void _startQuickMock(BuildContext context) {
    final tests = AppState.instance.mockTests;
    final targetTest = tests.firstWhere(
      (t) => t.examSlug == AppState.instance.selectedExamSlug,
      orElse: () => tests.first,
    );
    Navigator.push(context, smoothRoute(LiveTestScreen(test: targetTest)));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final preset = state.activePreset;
        final q = _searchQuery.trim().toLowerCase();
        final filteredPresets = state.exams.where((e) {
          if (q.isEmpty) return e.slug != 'wb-special-gk';
          return e.titleEn.toLowerCase().contains(q) ||
              e.titleBn.toLowerCase().contains(q) ||
              e.subtitle.toLowerCase().contains(q) ||
              e.conductingBody.toLowerCase().contains(q);
        }).toList();
        final latestAlert = state.alerts.isNotEmpty ? state.alerts.first : null;

        final matchingTests = q.isEmpty
            ? <MockTestSummary>[]
            : state.mockTests.where((t) {
                return t.title.toLowerCase().contains(q) ||
                    t.badge.toLowerCase().contains(q);
              }).toList();

        final goalMet = state.dailyAnswered >= state.dailyGoal;

        return SafeArea(
          child: RefreshIndicator(
            onRefresh: state.refreshLiveContent,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              children: [
                // Spacious Top Header with Left Hamburger Menu Drawer
                Row(
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Menu',
                      onPressed: widget.onOpenDrawer,
                      icon: const Icon(Icons.menu_rounded, size: 24),
                    ),
                    const SizedBox(width: 4),
                    const BrandLogoIcon(size: 34, radius: 9),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bengali Exam Sathi',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontSize: 17,
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          InkWell(
                            onTap: _openExamPicker,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    color: AppColors.saffronAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    '${preset.titleEn} 2026',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.labelMedium,
                                  ),
                                ),
                                const Icon(Icons.keyboard_arrow_down, size: 15),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Leaderboard & Report',
                      onPressed: () {
                        Navigator.push(
                          context,
                          smoothRoute(
                            const ProfileLeaderboardScreen(initialTab: 1),
                          ),
                        );
                      },
                      icon: const Icon(Icons.emoji_events_outlined, size: 22),
                    ),
                    IconButton(
                      tooltip: 'WB Exam Alerts',
                      onPressed: () {
                        Navigator.push(
                          context,
                          smoothRoute(const WbAlertsScreen()),
                        );
                      },
                      icon: const Badge(
                        smallSize: 8,
                        backgroundColor: AppColors.wrongCrimson,
                        child: Icon(Icons.notifications_none_rounded, size: 23),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Search Bar (concise hint so it never clips)
                TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: const InputDecoration(
                    hintText: 'Search WBCS, WBP, Food SI...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),

                if (matchingTests.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ...matchingTests.map(
                    (test) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(
                          Icons.quiz_outlined,
                          color: AppColors.bengalIndigo,
                        ),
                        title: Text(test.title),
                        subtitle: Text(
                          '${test.badge} • ${test.questions.length} Practice Qs',
                        ),
                        trailing: const Icon(Icons.play_arrow_rounded),
                        onTap: () {
                          Navigator.push(
                            context,
                            smoothRoute(LiveTestScreen(test: test)),
                          );
                        },
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                // Hero Readiness & Streak Card with Animated Progress Ring
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: state.readinessPercent),
                          duration: const Duration(milliseconds: 650),
                          curve: Curves.easeOutCubic,
                          builder: (context, val, _) {
                            return SizedBox(
                              width: 90,
                              height: 90,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 84,
                                    height: 84,
                                    child: CircularProgressIndicator(
                                      value: val,
                                      strokeWidth: 7,
                                      backgroundColor: AppColors.indigoSoftTint,
                                      color: AppColors.bengalIndigo,
                                      strokeCap: StrokeCap.round,
                                    ),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${(val * 100).round()}%',
                                        style: AppTheme.monoStyle(
                                          size: 17,
                                          weight: FontWeight.w800,
                                          color: Theme.of(context).colorScheme.primary,
                                        ),
                                      ),
                                      Text(
                                        'READY',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                              fontSize: 9.5,
                                              letterSpacing: 0.6,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.saffronSoftTint,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '🔥 ${state.streakDays} Days Streak',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(color: AppColors.reviewAmber),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        smoothRoute(
                                          const ProfileLeaderboardScreen(
                                            initialTab: 0,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      'Report →',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: AppColors.bengalIndigo,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${preset.titleEn} Target',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                goalMet
                                    ? "Goal Met: ${state.dailyAnswered} / ${state.dailyGoal} Qs ✓"
                                    : "Today's Goal: ${state.dailyAnswered} / ${state.dailyGoal} Qs",
                                style: AppTheme.monoStyle(
                                  size: 12,
                                  color: goalMet
                                      ? AppColors.correctGreen
                                      : AppColors.slateMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: (state.dailyAnswered / state.dailyGoal)
                                      .clamp(0.0, 1.0),
                                  minHeight: 5,
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () => _startQuickMock(context),
                                  child: const Text('Resume Practice →'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // Daily Micro-Learning
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      state.tr('দৈনিক অনুশীলন', 'Daily Micro-Learning'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      state.tr('লাইভ সিঙ্কড', 'Updated 6:00 AM'),
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _MicroActionCard(
                        badge: state.tr('৫ মিনিট • বাংলা/EN', '5 mins • বাংলা'),
                        title: state.tr('দৈনিক স্পিড কুইজ', 'Daily Speed Quiz'),
                        buttonLabel: state.tr('শুরু করুন', 'Start'),
                        isPrimary: true,
                        onTap: () => _startQuickMock(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MicroActionCard(
                        badge: state.tr('বাংলা ও জাতীয়', 'WB & National'),
                        title: state.tr('সাম্প্রতিক ঘটনাবলি', 'Current Affairs'),
                        buttonLabel: state.tr('পড়ুন', 'Read Now'),
                        isPrimary: false,
                        onTap: () => widget.onSwitchTab(3),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Target WB Exams Grid
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      state.tr('পশ্চিমবঙ্গ সরকারি পরীক্ষা', 'Target WB Exams'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () {
                        state.setTestsFilter('all');
                        widget.onSwitchTab(1);
                      },
                      child: Text(state.tr('সব দেখুন >', 'See All >')),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredPresets.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    mainAxisExtent: 92,
                  ),
                  itemBuilder: (context, index) {
                    final exam = filteredPresets[index];
                    return _ExamGridTile(
                      exam: exam,
                      icon: _iconForExam(exam.slug),
                      isSelected: exam.slug == state.selectedExamSlug,
                      onTap: () {
                        state.setSelectedExam(exam.slug, alsoFilterTests: true);
                        widget.onSwitchTab(1);
                      },
                    );
                  },
                ),
                const SizedBox(height: 14),

                // Smart Study Tools: Math Shortcuts & GK Pattern + Descriptive Guide
                Row(
                  children: [
                    Expanded(
                      child: _MicroActionCard(
                        badge: 'Chapter Formulas',
                        title: 'Math & WB GK Pattern',
                        buttonLabel: 'Open Guide',
                        isPrimary: true,
                        onTap: () {
                          Navigator.push(
                            context,
                            smoothRoute(const PatternNotesScreen()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MicroActionCard(
                        badge: 'Part-II & Mains',
                        title: 'Descriptive Mock',
                        buttonLabel: 'Write Now',
                        isPrimary: false,
                        onTap: () {
                          Navigator.push(
                            context,
                            smoothRoute(const DescriptiveExamScreen()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Previous Year Solved Papers (PYQ Archive) Quick Banner
                TactileScaleTap(
                  onTap: () {
                    state.setTestsFilter('all');
                    state.setTestsTypeFilter('pyp');
                    widget.onSwitchTab(1);
                  },
                  child: Card(
                    color: AppColors.indigoTintFor(context),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.bengalIndigo,
                            child: const Icon(
                              Icons.history_edu_rounded,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.tr(
                                    'বিগত বছরের প্রশ্নপত্র (PYQ ব্যাংক)',
                                    'Previous Year Solved Papers (PYQ)',
                                  ),
                                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                        color: AppColors.bengalIndigo,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'WBCS, WBP, Food SI, Clerkship, TET & ANM/GNM',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelMedium,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: AppColors.bengalIndigo),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Live WB Exam Alert Banner (synced with Supabase wb_exam_alerts)
                if (latestAlert != null)
                  TactileScaleTap(
                    onTap: () {
                      Navigator.push(context, smoothRoute(const WbAlertsScreen()));
                    },
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.wrongTintFor(context),
                              child: const Icon(
                                Icons.campaign_rounded,
                                color: AppColors.wrongCrimson,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    latestAlert.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.labelLarge,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${latestAlert.statusBadge} • ${latestAlert.deadlineLabel}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.labelMedium,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.indigoTintFor(context),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                state.tr('দেখুন →', 'View →'),
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(color: AppColors.bengalIndigo),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MicroActionCard extends StatelessWidget {
  final String badge;
  final String title;
  final String buttonLabel;
  final bool isPrimary;
  final VoidCallback onTap;

  const _MicroActionCard({
    required this.badge,
    required this.title,
    required this.buttonLabel,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TactileScaleTap(
      onTap: onTap,
      child: Card(
        color: isPrimary
            ? AppColors.indigoTintFor(context)
            : AppColors.saffronTintFor(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                badge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: isPrimary
                          ? AppColors.bengalIndigo
                          : AppColors.reviewAmber,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.inkFor(context),
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: isPrimary
                    ? ElevatedButton(onPressed: onTap, child: Text(buttonLabel))
                    : OutlinedButton(onPressed: onTap, child: Text(buttonLabel)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExamGridTile extends StatelessWidget {
  final WbExamPreset exam;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ExamGridTile({
    required this.exam,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TactileScaleTap(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : AppColors.whisperHairline,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.indigoSoftTint
                    : AppColors.saffronSoftTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 20,
                color: isSelected
                    ? AppColors.bengalIndigo
                    : AppColors.saffronAccent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exam.titleEn,
                    style: Theme.of(context).textTheme.labelLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    exam.subtitle,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontSize: 11.5,
                        ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
