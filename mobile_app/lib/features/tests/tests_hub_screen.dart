import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../data/mock_wb_data.dart';
import '../../data/models/exam_models.dart';
import 'live_test_screen.dart';

class TestsHubScreen extends StatefulWidget {
  const TestsHubScreen({super.key});

  @override
  State<TestsHubScreen> createState() => _TestsHubScreenState();
}

class _TestsHubScreenState extends State<TestsHubScreen> {
  String _selectedExam = 'all';
  String _selectedType = 'all';

  @override
  Widget build(BuildContext context) {
    final examFilters = [
      ('all', 'All WB'),
      ('wbcs-prelims', 'WBCS'),
      ('wbp-constable', 'WBP Police'),
      ('wbpsc-food-si', 'Food SI'),
      ('wb-primary-tet', 'Primary TET'),
    ];
    final typeFilters = [
      ('all', 'All'),
      ('full_mock', 'Full Length'),
      ('pyp', 'Previous Year'),
      ('sectional', 'Sectional'),
    ];

    final tests = MockWbData.mockTests.where((t) {
      final examOk = _selectedExam == 'all' || t.examSlug == _selectedExam;
      final typeOk = _selectedType == 'all' || t.testType == _selectedType;
      return examOk && typeOk;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                const Icon(Icons.quiz_outlined),
                const SizedBox(width: 10),
                Text(
                  'Mock Tests & PYP',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Exam Filter Tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: examFilters.map((item) {
                  final active = _selectedExam == item.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item.$2),
                      selected: active,
                      onSelected: (_) => setState(() => _selectedExam = item.$1),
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
                  final active = _selectedType == item.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(item.$2),
                      selected: active,
                      onSelected: (_) => setState(() => _selectedType = item.$1),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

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
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                          MaterialPageRoute<void>(
                            builder: (_) => LiveTestScreen(
                              test: MockWbData.mockTests.first,
                            ),
                          ),
                        );
                      },
                      child: const Text('Start Practice Mock →'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Official Pattern Test Series',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  '${tests.length} Tests',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
            const SizedBox(height: 10),

            ...tests.map((test) => _TestSeriesCard(test: test)),
          ],
        ),
      ),
    );
  }
}

class _TestSeriesCard extends StatelessWidget {
  final MockTestSummary test;

  const _TestSeriesCard({required this.test});

  @override
  Widget build(BuildContext context) {
    final negText = test.negativeMarks > 0
        ? '-${test.negativeMarks} Negative'
        : 'No Negative Marking';
    return Card(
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
                    color: AppColors.indigoSoftTint,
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
                    color: AppColors.slateMuted,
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
              '${test.totalQuestions} Qs • ${test.durationMinutes} mins • $negText • বাংলা/EN',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 13.5,
                  ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => LiveTestScreen(test: test),
                    ),
                  );
                },
                child: Text(
                  test.resumeQuestionIndex != null
                      ? 'Resume Test'
                      : 'Start Test →',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
