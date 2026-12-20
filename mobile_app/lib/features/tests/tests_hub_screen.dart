import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../shared/widgets.dart';
import '../vault/descriptive_exam_screen.dart';
import 'live_test_screen.dart';
import 'revision_hub_screen.dart';

class TestsHubScreen extends StatefulWidget {
  const TestsHubScreen({super.key});

  @override
  State<TestsHubScreen> createState() => _TestsHubScreenState();
}

class _TestsHubScreenState extends State<TestsHubScreen> {
  bool _showFullLockedQueue = false;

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
        final typeFilters = [
          ('all', 'All Types'),
          ('full_mock', 'Full Length'),
          ('pyp', 'Previous Year'),
          ('sectional', 'Sectional'),
        ];
        final diffFilters = [
          ('all', 'All Levels'),
          ('easy', 'Easy'),
          ('moderate', 'Moderate'),
          ('hard', 'Hard'),
        ];

        final tests = state.mockTests.where((t) {
          final examOk = selectedExam == 'all' || t.examSlug == selectedExam;
          final typeOk = selectedType == 'all' || t.testType == selectedType;
          final diffOk = selectedDiff == 'all' || t.difficulty == selectedDiff;
          return examOk && typeOk && diffOk;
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
            final typeCmp = typeRank(a.testType).compareTo(typeRank(b.testType));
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

        return Scaffold(
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () => state.refreshLiveContent(forceReload: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                Row(
                  children: [
                    const Icon(Icons.quiz_outlined),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        state.tr('মক টেস্ট ও প্রশ্নপত্র', 'Mock Tests & PYP'),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    const LanguageTogglePill(),
                  ],
                ),
                const SizedBox(height: 14),

                // Exam Filter Pills (All 6 WB Exam Categories)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: examFilters.map((item) {
                      final active = selectedExam == item.$1;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(item.$2),
                          selected: active,
                          onSelected: (_) => state.setTestsFilter(item.$1),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),

                // Test Type Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: typeFilters.map((item) {
                      final active = selectedType == item.$1;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(item.$2),
                          selected: active,
                          onSelected: (_) => state.setTestsTypeFilter(item.$1),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),

                // Difficulty Level Chips (Easy / Moderate / Hard)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: diffFilters.map((item) {
                      final active = selectedDiff == item.$1;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(item.$2),
                          selected: active,
                          onSelected: (_) =>
                              state.setTestsDifficultyFilter(item.$1),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),

                // Official Pattern Card when a specific WB exam is selected
                if (selectedPreset != null) ...[
                  Card(
                    color: AppColors.indigoTintFor(context),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            color: AppColors.primaryFor(context),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${selectedPreset.titleEn} (${selectedPreset.conductingBody} Official Pattern)',
                                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                        color: AppColors.primaryFor(context),
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${selectedPreset.totalQuestions} Qs (${selectedPreset.effectiveTotalMarks}M) • ${selectedPreset.durationMinutes}m • +${selectedPreset.positiveMarks} / ${selectedPreset.negativeMarks > 0 ? '-${selectedPreset.negativeMarks}' : 'No Neg'}',
                                  style: AppTheme.monoStyle(
                                    size: 11.5,
                                    color: AppColors.inkFor(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ] else ...[
                  // Featured All-Bengal Live Mock Banner
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.bengalIndigo,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            '● Sunday 10 AM • Free',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'All-Bengal WBCS Sunday Live Mock',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Official 200Q Pattern • State Rank List',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.reviewAmber,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                smoothRoute(
                                  LiveTestScreen(test: state.mockTests.first),
                                ),
                              );
                            },
                            child: const Text('Start Practice Mock →'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                // Quick Practice Shortcuts: Descriptive Writing & Revision Hub
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            smoothRoute(const DescriptiveExamScreen()),
                          );
                        },
                        icon: const Icon(Icons.edit_note_rounded, size: 18),
                        label: const Text(
                          'Descriptive',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            smoothRoute(const RevisionHubScreen()),
                          );
                        },
                        icon: const Icon(Icons.bookmarks_outlined, size: 18),
                        label: Text(
                          'Revision (${state.wrongQuestionIds.length + state.bookmarkedQuestionIds.length})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        state.tr('পশ্চিমবঙ্গ মক টেস্ট সিরিজ', 'Organized WB Exam Series'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${tests.length} Tests',
                      style: Theme.of(context).textTheme.labelMedium,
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
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              state.setTestsFilter('all');
                              state.setTestsTypeFilter('all');
                              state.setTestsDifficultyFilter('all');
                            },
                            child: const Text('Reset Filters'),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  ...activeAndReady.map((test) => _TestSeriesCard(test: test)),
                  ...nextLockedPreview.map((test) => _TestSeriesCard(test: test)),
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
                            () => _showFullLockedQueue = !_showFullLockedQueue,
                          ),
                          child: Text(_showFullLockedQueue ? 'Hide' : 'Show All'),
                        ),
                      ),
                    ),
                    if (_showFullLockedQueue) ...[
                      const SizedBox(height: 8),
                      ...deepLockedQueue.map((test) => _TestSeriesCard(test: test)),
                    ],
                  ],
                  if (state.hasMoreMocksFor(selectedExam) ||
                      state.isLoadingMoreMocks) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: state.isLoadingMoreMocks
                            ? null
                            : () => state.loadMoreMocksFor(selectedExam),
                        icon: state.isLoadingMoreMocks
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.cloud_download_outlined, size: 18),
                        label: Text(
                          state.isLoadingMoreMocks
                              ? 'Loading next mocks...'
                              : 'Load More Mocks from Cloud →',
                        ),
                      ),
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

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final hasDraft = state.hasDraftFor(test.id);
    final draftQ = (state.savedDraftIndexFor(test.id) ?? 0) + 1;
    final isCompleted = state.isTestCompleted(test.id);
    final prereq = state.prerequisiteMockFor(test);
    final isLocked = prereq != null;
    final negText = test.negativeMarks > 0
        ? '-${test.negativeMarks} Neg'
        : 'No Negative';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isLocked
                          ? AppColors.borderFor(context).withValues(alpha: 0.45)
                          : AppColors.indigoTintFor(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      test.badge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: isLocked
                                ? AppColors.mutedFor(context)
                                : AppColors.primaryFor(context),
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: switch (test.difficulty) {
                      'easy' => AppColors.correctTintFor(context),
                      'hard' => AppColors.saffronTintFor(context),
                      _ => AppColors.indigoTintFor(context),
                    },
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    switch (test.difficulty) {
                      'easy' => 'Easy',
                      'hard' => 'Hard',
                      _ => 'Moderate',
                    },
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontSize: 11,
                          color: switch (test.difficulty) {
                            'easy' => AppColors.correctFor(context),
                            'hard' => AppColors.amberFor(context),
                            _ => AppColors.primaryFor(context),
                          },
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                if (isCompleted) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.correctTintFor(context),
                      borderRadius: BorderRadius.circular(10),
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
                          'Completed',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                fontSize: 11,
                                color: AppColors.correctFor(context),
                              ),
                        ),
                      ],
                    ),
                  ),
                ] else if (isLocked) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.saffronTintFor(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 13,
                          color: AppColors.amberFor(context),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Locked',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                fontSize: 11,
                                color: AppColors.amberFor(context),
                              ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Text(
                    'Cutoff: ${test.estimatedCutoff.toStringAsFixed(1)}',
                    style: AppTheme.monoStyle(
                      size: 12,
                      color: AppColors.mutedFor(context),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Text(
              test.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: isLocked
                        ? AppColors.mutedFor(context)
                        : AppColors.inkFor(context),
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              '${test.questions.isNotEmpty ? '${test.questions.length} Qs Ready' : '${test.totalQuestions} Qs'} • Official Pattern (${test.effectiveTotalMarks}M, ${test.durationMinutes}m) • $negText',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 13.5,
                  ),
            ),
            if (isLocked) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.saffronTintFor(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_clock_outlined,
                      size: 18,
                      color: AppColors.amberFor(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.tr(
                          'আনলক করতে আগে "${prereq.title}" সম্পূর্ণ করুন। (PYQ ও প্র্যাকটিস সেট খোলা আছে)',
                          'Complete "${prereq.title}" first to unlock. (PYQ & Practice remain open)',
                        ),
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
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      smoothRoute(LiveTestScreen(test: prereq)),
                    );
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text(
                    state.tr('আগের মক শুরু করুন →', 'Start Prerequisite Mock →'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          smoothRoute(
                            LiveTestScreen(test: test, isPracticeMode: true),
                          ),
                        );
                      },
                      child: Text(
                        state.tr('প্র্যাকটিস মোড', 'Practice'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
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
                      child: Text(
                        hasDraft
                            ? 'Resume Q.$draftQ →'
                            : isCompleted
                                ? state.tr('পুনরায় দিন →', 'Re-Attempt →')
                                : state.tr('মক টেস্ট দিন →', 'Start Exam →'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
