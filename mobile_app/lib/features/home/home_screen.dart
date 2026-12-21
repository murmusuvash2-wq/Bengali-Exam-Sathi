import 'package:flutter/material.dart';
import '../../core/services/ota_update_service.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../alerts/wb_alerts_screen.dart';
import '../profile/profile_leaderboard_screen.dart';
import '../shared/widgets.dart';
import '../tests/live_test_screen.dart';
import '../tests/revision_hub_screen.dart';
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
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
    showAppModalSheet<void>(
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
    final targetTest = AppState.instance.createFreshQuickMock();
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
                // Spacious Top Header with Left Hamburger Menu Drawer (fits 360dp cleanly)
                Row(
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Menu',
                      onPressed: widget.onOpenDrawer,
                      icon: const Icon(Icons.menu_rounded, size: 24),
                    ),
                    const SizedBox(width: 2),
                    const BrandLogoIcon(size: 30, radius: 8),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Exam Sathi',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontSize: 16,
                                  color: AppColors.primaryFor(context),
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          InkWell(
                            onTap: _openExamPicker,
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: AppColors.amberFor(context),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      state.tr(preset.titleBn, preset.titleEn),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.labelMedium,
                                    ),
                                  ),
                                  const Icon(Icons.keyboard_arrow_down, size: 15),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const LanguageTogglePill(),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'WB Exam Alerts',
                      onPressed: () {
                        Navigator.push(
                          context,
                          smoothRoute(const WbAlertsScreen()),
                        );
                      },
                      icon: Badge(
                        smallSize: 8,
                        backgroundColor: AppColors.wrongFor(context),
                        child: const Icon(Icons.notifications_none_rounded, size: 23),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Search Bar with instant Clear button
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: state.tr(
                      'WBCS, WBP, Food SI, TET খুঁজুন...',
                      'Search WBCS, WBP, Food SI...',
                    ),
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                ),

                if (q.isNotEmpty && matchingTests.isEmpty && filteredPresets.isEmpty) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              state.tr(
                                '"$q" সম্পর্কিত কোনো পরীক্ষা বা মক টেস্ট পাওয়া যায়নি।',
                                'No exams or mock tests match "$q".',
                              ),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                if (matchingTests.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ...matchingTests.map((test) {
                    final locked = state.isTestLocked(test);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          locked ? Icons.lock_outline_rounded : Icons.quiz_outlined,
                          color: locked
                              ? AppColors.mutedFor(context)
                              : AppColors.primaryFor(context),
                        ),
                        title: Text(test.title),
                        subtitle: Text(
                          '${test.badge} • ${test.questions.isNotEmpty ? test.questions.length : test.totalQuestions} Practice Qs',
                        ),
                        trailing: Icon(
                          locked ? Icons.lock_rounded : Icons.play_arrow_rounded,
                        ),
                        onTap: () {
                          if (locked) {
                            final prev = state.prerequisiteMockFor(test);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Complete "${prev?.title ?? 'previous mock'}" first to unlock.',
                                ),
                              ),
                            );
                            return;
                          }
                          Navigator.push(
                            context,
                            smoothRoute(LiveTestScreen(test: test)),
                          );
                        },
                      ),
                    );
                  }),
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
                          duration: (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
                              ? Duration.zero
                              : const Duration(milliseconds: 650),
                          curve: Curves.easeOutCubic,
                          builder: (context, val, _) {
                            return SizedBox(
                              width: 88,
                              height: 88,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 82,
                                    height: 82,
                                    child: CircularProgressIndicator(
                                      value: val,
                                      strokeWidth: 7,
                                      backgroundColor: AppColors.indigoTintFor(context),
                                      color: AppColors.primaryFor(context),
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
                                          color: AppColors.primaryFor(context),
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
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.saffronTintFor(context),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '🔥 ${state.streakDays}d ${state.tr('স্ট্রিক', 'Streak')}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(color: AppColors.amberFor(context)),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(8),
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
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 4,
                                      ),
                                      child: Text(
                                        state.tr('রিপোর্ট →', 'Report →'),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                              color: AppColors.primaryFor(context),
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${preset.titleEn} ${state.tr('টার্গেট', 'Target')}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                goalMet
                                    ? "${state.tr('লক্ষ্য পূর্ণ', 'Goal Met')}: ${state.dailyAnswered} / ${state.dailyGoal} Qs ✓"
                                    : "${state.tr('আজকের লক্ষ্য', "Today's Goal")}: ${state.dailyAnswered} / ${state.dailyGoal} Qs",
                                style: AppTheme.monoStyle(
                                  size: 12,
                                  color: goalMet
                                      ? AppColors.correctFor(context)
                                      : AppColors.mutedFor(context),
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
                              PrimaryCtaButton(
                                label: state.tr(
                                  'মক টেস্ট শুরু করুন →',
                                  'Resume Practice →',
                                ),
                                onTap: () {
                                  state.setTestsFilter(state.selectedExamSlug);
                                  widget.onSwitchTab(1);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // Target WB Exams Horizontal Switcher + Cutoff Quick Access
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        state.tr('টার্গেট পরীক্ষা', 'Target WB Exams'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 36),
                      ),
                      onPressed: () => showCutoffArchiveSheet(
                        context,
                        focusExamSlug: state.selectedExamSlug,
                      ),
                      icon: const Icon(Icons.analytics_outlined, size: 16),
                      label: Text(state.tr('কাটঅফ', 'Cutoffs')),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 36),
                      ),
                      onPressed: () {
                        state.setTestsFilter('all');
                        widget.onSwitchTab(1);
                      },
                      child: Text(state.tr('সব >', 'All >')),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 94,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: filteredPresets.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final exam = filteredPresets[index];
                      return SizedBox(
                        width: 210,
                        child: _ExamGridTile(
                          exam: exam,
                          icon: _iconForExam(exam.slug),
                          isSelected: exam.slug == state.selectedExamSlug,
                          onTap: () {
                            state.setSelectedExam(exam.slug, alsoFilterTests: true);
                            widget.onSwitchTab(1);
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Unified 2x2 Quick Prep & Smart Study Grid
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        state.tr('দৈনিক অনুশীলন ও স্টাডি টুলস', 'Quick Prep & Study Tools'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      state.tr('সকাল ৬টা আপডেট', 'Updated 6:00 AM'),
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _MicroActionCard(
                          badge: state.tr('৫ মিনিট • নতুন ১০ প্রশ্ন', '5 mins • Fresh 10 Qs'),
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
                ),
                const SizedBox(height: 12),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _MicroActionCard(
                          badge: state.tr('অধ্যায় ও ফর্মুলা', 'Chapter Formulas'),
                          title: state.tr('গণিত ও WB GK প্যাটার্ন', 'Math & WB GK Pattern'),
                          buttonLabel: state.tr('নোটস খুলুন', 'Open Guide'),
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
                        child: state.activeExamHasDescriptive
                            ? _MicroActionCard(
                                badge: state.tr('পার্ট-২ ও মেইনস', 'Part-II & Mains'),
                                title: state.tr('বর্ণনামূলক মক টেস্ট', 'Descriptive Mock'),
                                buttonLabel: state.tr('এখনই লিখুন', 'Write Now'),
                                isPrimary: false,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    smoothRoute(const DescriptiveExamScreen()),
                                  );
                                },
                              )
                            : _MicroActionCard(
                                badge: state.tr('ভুল ও বুকমার্ক', 'Saved & Wrong'),
                                title: state.tr('রিভিশন ও ভুল প্রশ্ন', 'Revision Hub'),
                                buttonLabel: state.tr('রিভিশন করুন', 'Revise Now'),
                                isPrimary: false,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    smoothRoute(const RevisionHubScreen()),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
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
                                        color: AppColors.primaryFor(context),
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
                          Icon(Icons.chevron_right_rounded, color: AppColors.primaryFor(context)),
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
                              child: Icon(
                                Icons.campaign_rounded,
                                color: AppColors.wrongFor(context),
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
                                    ?.copyWith(color: AppColors.primaryFor(context)),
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
                          ? AppColors.primaryFor(context)
                          : AppColors.amberFor(context),
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 14.5,
                      height: 1.35,
                      color: AppColors.inkFor(context),
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const Spacer(),
              const SizedBox(height: 12),
              isPrimary
                  ? PrimaryCtaButton(
                      label: buttonLabel,
                      height: 40,
                      onTap: onTap,
                    )
                  : TonalActionButton(
                      label: buttonLabel,
                      height: 40,
                      onTap: onTap,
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryFor(context)
                : AppColors.borderFor(context),
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.indigoTintFor(context)
                    : AppColors.saffronTintFor(context),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 19,
                color: isSelected
                    ? AppColors.primaryFor(context)
                    : AppColors.amberFor(context),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exam.titleEn,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: 13,
                          height: 1.25,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    exam.subtitle,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontSize: 11.5,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
