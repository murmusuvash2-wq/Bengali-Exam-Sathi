import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../shared/widgets.dart';
import '../vault/descriptive_exam_screen.dart';
import 'live_test_screen.dart';
import 'result_analytics_screen.dart';
import 'revision_hub_screen.dart';
import 'topic_drills_screen.dart';

class TestsHubScreen extends StatefulWidget {
  const TestsHubScreen({super.key});

  @override
  State<TestsHubScreen> createState() => _TestsHubScreenState();
}

class _TestsHubScreenState extends State<TestsHubScreen> {
  bool _showFullLockedQueue = false;
  String _sectionalSubject = 'all';

  bool _matchesSubject(MockTestSummary t, String subjectKey) {
    if (subjectKey == 'all') return true;
    final title = '${t.title} ${t.badge}'.toLowerCase();
    return switch (subjectKey) {
      'gk' => title.contains('gk') ||
          title.contains('general') ||
          title.contains('history') ||
          title.contains('geography') ||
          title.contains('polity') ||
          title.contains('current'),
      'math' => title.contains('math') || title.contains('arithmetic'),
      'english' => title.contains('english') || title.contains('grammar'),
      'reasoning' => title.contains('reasoning') || title.contains('mental'),
      'science' => title.contains('science') ||
          title.contains('tet') ||
          title.contains('cdp') ||
          title.contains('evs') ||
          title.contains('anm'),
      _ => true,
    };
  }

  String _shortExamLabel(WbExamPreset e) {
    switch (e.slug) {
      case 'wbcs-prelims':
        return 'WBCS';
      case 'wbp-constable':
        return 'WBP';
      case 'wbpsc-food-si':
        return 'Food SI';
      case 'wb-primary-tet':
        return 'Primary TET';
      case 'wbpsc-clerkship':
        return 'Clerkship';
      case 'anm-gnm':
        return 'ANM & GNM';
      case 'wb-special-gk':
        return 'WB GK';
      default:
        return e.titleEn;
    }
  }

  void _openExamSwitcher(
    BuildContext context,
    AppState state,
    List<(String, String)> examFilters,
  ) {
    showAppModalSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.school_outlined, color: AppColors.primaryFor(ctx)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.tr('পরীক্ষা নির্বাচন করুন', 'Switch Exam Category'),
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: examFilters.map((item) {
                    final active = state.testsFilterSlug == item.$1;
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      tileColor: active ? AppColors.indigoTintFor(ctx) : null,
                      leading: Icon(
                        active
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: active
                            ? AppColors.primaryFor(ctx)
                            : AppColors.mutedFor(ctx),
                      ),
                      title: Text(
                        item.$2,
                        style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w600,
                              color: active
                                  ? AppColors.primaryFor(ctx)
                                  : AppColors.inkFor(ctx),
                            ),
                      ),
                      onTap: () {
                        state.setTestsFilter(item.$1);
                        Navigator.pop(ctx);
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openFilterSheet(BuildContext context, AppState state) {
    final diffFilters = [
      ('all', 'All Levels', 'Mixed official paper tiers'),
      ('easy', 'Easy', 'Foundation & high-confidence practice'),
      ('moderate', 'Moderate', 'Balanced exam difficulty'),
      ('hard', 'Hard', 'Ranker analytical & tricky cutoff papers'),
    ];
    showAppModalSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.tune_rounded, color: AppColors.primaryFor(ctx)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.tr('কঠিনতার স্তর', 'Difficulty Filter'),
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      state.setTestsDifficultyFilter('all');
                      state.setTestsTypeFilter('all');
                      Navigator.pop(ctx);
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...diffFilters.map((d) {
                final active = state.testsDifficultyFilter == d.$1;
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: active ? AppColors.indigoTintFor(ctx) : null,
                  leading: Icon(
                    active ? Icons.check_circle_rounded : Icons.circle_outlined,
                    color: active
                        ? AppColors.primaryFor(ctx)
                        : AppColors.mutedFor(ctx),
                  ),
                  title: Text(d.$2),
                  subtitle: Text(d.$3),
                  onTap: () {
                    state.setTestsDifficultyFilter(d.$1);
                    Navigator.pop(ctx);
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final selectedExam = state.testsFilterSlug;
        final selectedType = state.testsTypeFilter;
        final selectedDiff = state.testsDifficultyFilter;

        final Map<String, String> dynamicExams = {
          for (final e in state.exams) e.slug: _shortExamLabel(e),
        };
        for (final t in state.mockTests) {
          dynamicExams.putIfAbsent(
            t.examSlug,
            () => t.badge.isNotEmpty ? t.badge : t.examSlug.toUpperCase(),
          );
        }
        final examFilters = [
          ('all', 'All WB'),
          ...dynamicExams.entries.map((e) => (e.key, e.value)),
        ];
        final typeTabs = [
          ('all', state.tr('সব', 'All')),
          ('full_mock', state.tr('ফুল মক', 'Full Mocks')),
          ('pyp', 'PYQ'),
          ('sectional', state.tr('সেকশনাল', 'Sectional')),
        ];

        final tests = state.mockTests.where((t) {
          final examOk = selectedExam == 'all' || t.examSlug == selectedExam;
          final typeOk = selectedType == 'all' || t.testType == selectedType;
          final diffOk = selectedDiff == 'all' || t.difficulty == selectedDiff;
          final subjOk = selectedType != 'sectional' ||
              _matchesSubject(t, _sectionalSubject);
          return examOk && typeOk && diffOk && subjOk;
        }).toList()
          ..sort((a, b) {
            final examCmp = a.examSlug.compareTo(b.examSlug);
            if (examCmp != 0) return examCmp;
            int typeRank(String t) => switch (t) {
                  'daily_quiz' => 0,
                  'full_mock' => 1,
                  'pyp' => 2,
                  _ => 3,
                };
            final typeCmp =
                typeRank(a.testType).compareTo(typeRank(b.testType));
            if (typeCmp != 0) return typeCmp;
            return a.title.compareTo(b.title);
          });

        final activeAndReady = <MockTestSummary>[];
        final nextLockedPreview = <MockTestSummary>[];
        final deepLockedQueue = <MockTestSummary>[];
        final seenLockedExam = <String>{};

        for (final t in tests) {
          if (!state.isTestLocked(t)) {
            activeAndReady.add(t);
          } else if (!seenLockedExam.contains(t.examSlug)) {
            seenLockedExam.add(t.examSlug);
            nextLockedPreview.add(t);
          } else {
            deepLockedQueue.add(t);
          }
        }

        final selectedPreset = selectedExam == 'all'
            ? null
            : state.exams.firstWhere(
                (e) => e.slug == selectedExam,
                orElse: () => state.exams.first,
              );
        final activeExamLabel = examFilters
            .firstWhere((e) => e.$1 == selectedExam, orElse: () => ('all', 'All WB'))
            .$2;

        return Scaffold(
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () => state.refreshLiveContent(forceReload: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  // 1. Clean Top Bar: Exam Dropdown Pill + Language + Difficulty Filter
                  Row(
                    children: [
                      Expanded(
                        child: TactileScaleTap(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () =>
                              _openExamSwitcher(context, state, examFilters),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppColors.indigoTintFor(context),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.quiz_outlined,
                                  size: 18,
                                  color: AppColors.primaryFor(context),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    activeExamLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryFor(context),
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                  color: AppColors.primaryFor(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const LanguageTogglePill(),
                      const SizedBox(width: 6),
                      TactileScaleTap(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _openFilterSheet(context, state),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: selectedDiff != 'all'
                                ? AppColors.saffronTintFor(context)
                                : Theme.of(context).cardTheme.color,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selectedDiff != 'all'
                                  ? AppColors.amberFor(context)
                                  : AppColors.borderFor(context),
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                Icons.tune_rounded,
                                size: 20,
                                color: selectedDiff != 'all'
                                    ? AppColors.amberFor(context)
                                    : AppColors.inkFor(context),
                              ),
                              if (selectedDiff != 'all')
                                Positioned(
                                  top: 9,
                                  right: 9,
                                  child: Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: AppColors.amberFor(context),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 2. Single Clean Segmented Category Tabs (no triple chip stack!)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderFor(context)),
                    ),
                    child: Row(
                      children: typeTabs.map((item) {
                        final active = selectedType == item.$1;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => state.setTestsTypeFilter(item.$1),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.bengalIndigo
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                item.$2,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: active
                                          ? Colors.white
                                          : AppColors.mutedFor(context),
                                      fontWeight: active
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                    ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  // Subject filter pills when Sectional (25-Q Quick Tests) is selected
                  if (selectedType == 'sectional') ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 38,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          ('all', 'All Subjects'),
                          ('gk', 'GK & GS'),
                          ('math', 'Math'),
                          ('english', 'English'),
                          ('reasoning', 'Reasoning'),
                          ('science', 'Science & TET'),
                        ].map((s) {
                          final active = _sectionalSubject == s.$1;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              visualDensity: VisualDensity.compact,
                              label: Text(s.$2),
                              selected: active,
                              onSelected: (_) =>
                                  setState(() => _sectionalSubject = s.$1),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],

                  // Optional slim active difficulty badge when filtered
                  if (selectedDiff != 'all') ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        InputChip(
                          label: Text(
                            'Level: ${selectedDiff[0].toUpperCase()}${selectedDiff.substring(1)}',
                          ),
                          onDeleted: () => state.setTestsDifficultyFilter('all'),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),

                  // 3. Compact Pattern / Cutoff Strip + Quick Tools Row
                  if (selectedPreset != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.indigoTintFor(context),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            size: 18,
                            color: AppColors.primaryFor(context),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${selectedPreset.titleEn}: ${selectedPreset.totalQuestions}Q (${selectedPreset.effectiveTotalMarks}M, ${selectedPreset.durationMinutes}m) • +${selectedPreset.positiveMarks} / ${selectedPreset.negativeMarks > 0 ? '-${selectedPreset.negativeMarks}' : 'No Neg'}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: AppColors.primaryFor(context),
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => showCutoffArchiveSheet(
                              context,
                              focusExamSlug: selectedPreset.slug,
                            ),
                            child: Text(state.tr('কাটঅফ', 'Cutoffs')),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1E3A8A), Color(0xFF2D4EC4)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.bengalIndigo.withValues(alpha: 0.2),
                            offset: const Offset(0, 6),
                            blurRadius: 14,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'All-Bengal Live Sunday Mock',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Exam Level • State Rank List',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          PrimaryCtaButton(
                            label: 'Start →',
                            warmAccent: true,
                            height: 40,
                            onTap: () {
                              final target = state.mockTests.firstWhere(
                                (m) => m.examSlug == state.selectedExamSlug,
                                orElse: () => state.mockTests.first,
                              );
                              Navigator.push(
                                context,
                                smoothRoute(LiveTestScreen(test: target)),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),

                  // 4. Compact Tools Strip (Revision, Topic Drills & optional Descriptive)
                  Builder(
                    builder: (context) {
                      final showDescriptive = selectedExam == 'all'
                          ? state.activeExamHasDescriptive
                          : WbExamPreset.supportsDescriptiveForSlug(selectedExam);
                      final targetExam = selectedExam == 'all'
                          ? state.selectedExamSlug
                          : selectedExam;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TonalActionButton(
                                  label:
                                      '${state.tr('রিভিশন', 'Revision')} (${state.wrongQuestionIds.length + state.bookmarkedQuestionIds.length})',
                                  icon: Icons.bookmarks_outlined,
                                  height: 42,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      smoothRoute(const RevisionHubScreen()),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TonalActionButton(
                                  label: state.tr('টপিক প্র্যাকটিস', 'Topic Drills'),
                                  icon: Icons.category_outlined,
                                  height: 42,
                                  foregroundColor: AppColors.primaryFor(context),
                                  backgroundColor: AppColors.indigoTintFor(context),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      smoothRoute(
                                        TopicDrillsScreen(
                                          initialExamSlug: targetExam,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          if (showDescriptive) ...[
                            const SizedBox(height: 8),
                            TonalActionButton(
                              label: state.tr(
                                'বর্ণনামূলক মেনস অনুশীলন',
                                'Descriptive Mains Practice',
                              ),
                              icon: Icons.edit_note_rounded,
                              height: 40,
                              foregroundColor: AppColors.amberFor(context),
                              backgroundColor: AppColors.saffronTintFor(context),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  smoothRoute(const DescriptiveExamScreen()),
                                );
                              },
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          state.tr(
                            'মক টেস্ট ও প্র্যাকটিস সেট',
                            'Available Test Series',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardTheme.color,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.borderFor(context)),
                        ),
                        child: Text(
                          '${tests.length} Tests',
                          style: AppTheme.monoStyle(
                            size: 11.5,
                            color: AppColors.mutedFor(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (tests.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Text('No tests match this filter combination.'),
                            const SizedBox(height: 10),
                            TonalActionButton(
                              label: 'Reset Filters',
                              icon: Icons.refresh_rounded,
                              onTap: () {
                                state.setTestsFilter('all');
                                state.setTestsTypeFilter('all');
                                state.setTestsDifficultyFilter('all');
                              },
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    ...activeAndReady.map((test) => _TestSeriesCard(test: test)),
                    ...nextLockedPreview
                        .map((test) => _TestSeriesCard(test: test)),
                    if (deepLockedQueue.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Card(
                        child: ListTile(
                          leading: Icon(
                            _showFullLockedQueue
                                ? Icons.expand_less_rounded
                                : Icons.lock_clock_outlined,
                            color: AppColors.amberFor(context),
                          ),
                          title: Text(
                            state.tr(
                              'পরবর্তী লকড মক সিরিজ (${deepLockedQueue.length}টি)',
                              'Upcoming Locked Queue (${deepLockedQueue.length})',
                            ),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          subtitle: Text(
                            state.tr(
                              'আগের মক শেষ হলেই ধাপে ধাপে আনলক হবে',
                              'Unlocks sequentially as you finish earlier mocks',
                            ),
                          ),
                          trailing: TextButton(
                            onPressed: () => setState(
                              () =>
                                  _showFullLockedQueue = !_showFullLockedQueue,
                            ),
                            child: Text(
                              _showFullLockedQueue ? 'Hide' : 'Show All',
                            ),
                          ),
                        ),
                      ),
                      if (_showFullLockedQueue) ...[
                        const SizedBox(height: 8),
                        ...deepLockedQueue
                            .map((test) => _TestSeriesCard(test: test)),
                      ],
                    ],
                    if (state.hasMoreMocksFor(selectedExam) ||
                        state.isLoadingMoreMocks) ...[
                      const SizedBox(height: 12),
                      TonalActionButton(
                        label: state.isLoadingMoreMocks
                            ? 'Loading next mocks...'
                            : 'Load More Mocks from Cloud →',
                        icon: Icons.cloud_download_outlined,
                        onTap: state.isLoadingMoreMocks
                            ? null
                            : () => state.loadMoreMocksFor(selectedExam),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TestSeriesCard extends StatelessWidget {
  final MockTestSummary test;

  const _TestSeriesCard({required this.test});

  void _openTestBriefSheet(
    BuildContext context,
    MockTestSummary test,
    bool hasDraft,
    int draftQ,
  ) {
    final state = AppState.instance;
    final negText =
        test.negativeMarks > 0 ? '-${test.negativeMarks} per wrong' : 'No negative marking';
    showAppModalSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.indigoTintFor(ctx),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      test.badge,
                      style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                            color: AppColors.primaryFor(ctx),
                          ),
                    ),
                  ),
                  const Spacer(),
                  const LanguageTogglePill(),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                test.title,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetaChip(
                    icon: Icons.help_outline_rounded,
                    label: '${test.totalQuestions} Qs',
                  ),
                  _MetaChip(
                    icon: Icons.stars_outlined,
                    label: '${test.effectiveTotalMarks} Marks',
                  ),
                  _MetaChip(
                    icon: Icons.timer_outlined,
                    label: '${test.durationMinutes} Mins',
                  ),
                  _MetaChip(
                    icon: Icons.rule_rounded,
                    label: '+${test.positiveMarks} / $negText',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                state.tr(
                  'পরীক্ষার নিয়ম: প্রতি প্রশ্নে বাংলা-ইংরেজি সুইচ করতে পারবেন। সেভ করলে পরে রিজিউম করা যাবে।',
                  'CBT Rules: Switch বাংলা/English anytime on any question. Pause anytime to auto-save your progress.',
                ),
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: TonalActionButton(
                      label: 'Practice Mode',
                      icon: Icons.school_outlined,
                      onTap: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          smoothRoute(
                            LiveTestScreen(test: test, isPracticeMode: true),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: PrimaryCtaButton(
                      label: hasDraft ? 'Resume Q.$draftQ →' : 'Launch Exam →',
                      icon: Icons.play_arrow_rounded,
                      warmAccent: hasDraft,
                      onTap: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          smoothRoute(
                            LiveTestScreen(
                              test: test,
                              restoreSavedDraft: hasDraft,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final hasDraft = state.hasDraftFor(test.id);
    final draftQ = (state.savedDraftIndexFor(test.id) ?? 0) + 1;
    final isCompleted = state.isTestCompleted(test.id);
    final latestAttempt = state.latestAttemptFor(test.id);
    final isCachedOffline = state.isTestCachedOffline(test.id);
    final prereq = state.prerequisiteMockFor(test);
    final isLocked = prereq != null;
    final negText =
        test.negativeMarks > 0 ? '-${test.negativeMarks}' : 'No Neg';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: isLocked
            ? null
            : () => _openTestBriefSheet(context, test, hasDraft, draftQ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Metadata Pills
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: switch (test.difficulty) {
                        'easy' => AppColors.correctTintFor(context),
                        'hard' => AppColors.saffronTintFor(context),
                        _ => AppColors.indigoTintFor(context),
                      },
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      switch (test.difficulty) {
                        'easy' => 'Easy',
                        'hard' => 'Hard',
                        _ => 'Moderate',
                      },
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: switch (test.difficulty) {
                              'easy' => AppColors.correctFor(context),
                              'hard' => AppColors.amberFor(context),
                              _ => AppColors.primaryFor(context),
                            },
                          ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.correctTintFor(context),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 13,
                            color: AppColors.correctFor(context),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            latestAttempt != null
                                ? '${latestAttempt.score.toStringAsFixed(1)}/${latestAttempt.maxScore.toStringAsFixed(0)}'
                                : 'Completed',
                            style: AppTheme.monoStyle(
                              size: 11,
                              weight: FontWeight.w700,
                              color: AppColors.correctFor(context),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (isLocked)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.saffronTintFor(context),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 12,
                            color: AppColors.amberFor(context),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Locked',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  fontSize: 11,
                                  color: AppColors.amberFor(context),
                                ),
                          ),
                        ],
                      ),
                    )
                  else if (isCachedOffline)
                    Icon(
                      Icons.offline_pin_rounded,
                      size: 16,
                      color: AppColors.correctFor(context),
                    ),
                  const Spacer(),
                  Text(
                    'Cutoff ${test.estimatedCutoff.toStringAsFixed(1)}',
                    style: AppTheme.monoStyle(
                      size: 11.5,
                      color: AppColors.mutedFor(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                test.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isLocked
                          ? AppColors.mutedFor(context)
                          : AppColors.inkFor(context),
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 10),

              // 3-Icon Scannable Stat Row
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _MetaChip(
                    icon: Icons.timer_outlined,
                    label: '${test.durationMinutes}m',
                  ),
                  _MetaChip(
                    icon: Icons.help_outline_rounded,
                    label: '${test.totalQuestions} Qs',
                  ),
                  _MetaChip(
                    icon: Icons.stars_outlined,
                    label: '${test.effectiveTotalMarks}M ($negText)',
                  ),
                ],
              ),

              if (isLocked) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.saffronTintFor(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lock_clock_outlined,
                        size: 17,
                        color: AppColors.amberFor(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.tr(
                            'আগে "${prereq.title}" শেষ করুন',
                            'Finish "${prereq.title}" first to unlock',
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: AppColors.inkFor(context),
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TonalActionButton(
                  label: state.tr('আগের মক খুলুন →', 'Open Prerequisite →'),
                  icon: Icons.play_arrow_rounded,
                  height: 44,
                  foregroundColor: AppColors.amberFor(context),
                  backgroundColor: AppColors.saffronTintFor(context),
                  onTap: () {
                    Navigator.push(
                      context,
                      smoothRoute(LiveTestScreen(test: prereq)),
                    );
                  },
                ),
              ] else ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: TonalActionButton(
                        label: latestAttempt != null
                            ? state.tr('রি-অ্যাটেম্পট', 'Re-Attempt')
                            : state.tr('প্র্যাকটিস', 'Practice'),
                        icon: latestAttempt != null
                            ? Icons.replay_rounded
                            : Icons.school_outlined,
                        height: 46,
                        onTap: () {
                          Navigator.push(
                            context,
                            smoothRoute(
                              LiveTestScreen(
                                test: test,
                                isPracticeMode: latestAttempt == null,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 6,
                      child: PrimaryCtaButton(
                        label: latestAttempt != null
                            ? state.tr('বিশ্লেষণ দেখুন', 'View Analysis →')
                            : hasDraft
                                ? 'Resume Q.$draftQ →'
                                : state.tr('মক শুরু করুন', 'Start Mock →'),
                        icon: latestAttempt != null
                            ? Icons.analytics_outlined
                            : Icons.play_arrow_rounded,
                        warmAccent: hasDraft,
                        height: 46,
                        onTap: () {
                          if (latestAttempt != null) {
                            Navigator.push(
                              context,
                              smoothRoute(
                                ResultAnalyticsScreen(result: latestAttempt),
                              ),
                            );
                            return;
                          }
                          Navigator.push(
                            context,
                            smoothRoute(
                              LiveTestScreen(
                                test: test,
                                restoreSavedDraft: hasDraft,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.mutedFor(context)),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTheme.monoStyle(
              size: 11.5,
              color: AppColors.inkFor(context),
            ),
          ),
        ],
      ),
    );
  }
}
