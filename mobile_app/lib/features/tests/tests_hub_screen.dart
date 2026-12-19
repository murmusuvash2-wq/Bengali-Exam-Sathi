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
  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final selectedExam = state.testsFilterSlug;
        final selectedType = state.testsTypeFilter;

        final examFilters = [
          ('all', 'All WB'),
          ('wbcs-prelims', 'WBCS'),
          ('wbp-constable', 'WBP'),
          ('wbpsc-food-si', 'Food SI'),
          ('wb-primary-tet', 'Primary TET'),
          ('wbpsc-clerkship', 'Clerkship'),
          ('anm-gnm', 'ANM & GNM'),
          ('wb-special-gk', 'WB GK'),
        ];
        final typeFilters = [
          ('all', 'All Types'),
          ('full_mock', 'Full Length'),
          ('pyp', 'Previous Year'),
          ('sectional', 'Sectional'),
        ];

        final tests = state.mockTests.where((t) {
          final examOk = selectedExam == 'all' || t.examSlug == selectedExam;
          final typeOk = selectedType == 'all' || t.testType == selectedType;
          return examOk && typeOk;
        }).toList();

        final selectedPreset = selectedExam == 'all'
            ? null
            : state.exams.firstWhere(
                (e) => e.slug == selectedExam,
                orElse: () => state.exams.first,
              );

        return Scaffold(
          body: SafeArea(
            child: ListView(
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
                const SizedBox(height: 14),

                // Official Pattern Card when a specific WB exam is selected
                if (selectedPreset != null) ...[
                  Card(
                    color: AppColors.indigoTintFor(context),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.verified_outlined,
                            color: AppColors.bengalIndigo,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${selectedPreset.titleEn} (${selectedPreset.conductingBody} Official Pattern)',
                                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                        color: AppColors.bengalIndigo,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${selectedPreset.totalQuestions} Qs • ${selectedPreset.durationMinutes} mins • +${selectedPreset.positiveMarks} / ${selectedPreset.negativeMarks > 0 ? '-${selectedPreset.negativeMarks}' : 'No Negative'}',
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
                              backgroundColor: AppColors.saffronAccent,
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
                        label: const Text('Descriptive Mock'),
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
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      state.tr('পশ্চিমবঙ্গ মক টেস্ট সিরিজ', 'Organized WB Exam Series'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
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
                            },
                            child: const Text('Reset Filters'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...tests.map((test) => _TestSeriesCard(test: test)),
              ],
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
    final negText = test.negativeMarks > 0
        ? '-${test.negativeMarks} Neg'
        : 'No Negative';
    return TactileScaleTap(
      onTap: () {
        Navigator.push(
          context,
          smoothRoute(
            LiveTestScreen(test: test, restoreSavedDraft: hasDraft),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.indigoTintFor(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      test.badge,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: AppColors.bengalIndigo,
                          ),
                    ),
                  ),
                  Text(
                    'Cutoff: ${test.estimatedCutoff.toStringAsFixed(1)}',
                    style: AppTheme.monoStyle(
                      size: 12,
                      color: AppColors.mutedFor(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                test.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                '${test.questions.length} Practice Qs • Official ${test.totalQuestions}Q (${test.durationMinutes}m) • $negText',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 13.5,
                    ),
              ),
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
                      child: Text(state.tr('প্র্যাকটিস মোড', 'Practice')),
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
                            : state.tr('মক টেস্ট দিন →', 'Start Exam →'),
                      ),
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
}
