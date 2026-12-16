import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../ai_sathi/ai_sathi_screen.dart';
import '../shared/widgets.dart';

class SolutionsScreen extends StatefulWidget {
  final TestAttemptResult result;

  const SolutionsScreen({super.key, required this.result});

  @override
  State<SolutionsScreen> createState() => _SolutionsScreenState();
}

class _SolutionsScreenState extends State<SolutionsScreen> {
  String _filter = 'all';
  int _pos = 0;

  List<int> _filteredIndices() {
    final total = widget.result.test.questions.length;
    final list = <int>[];
    for (var i = 0; i < total; i++) {
      final chosen = widget.result.selectedAnswers[i];
      final q = widget.result.test.questions[i];
      if (_filter == 'wrong' && (chosen == null || chosen == q.correctIndex)) {
        continue;
      }
      if (_filter == 'skipped' && chosen != null) {
        continue;
      }
      if (_filter == 'saved' &&
          !AppState.instance.bookmarkedQuestionIds.contains(q.id)) {
        continue;
      }
      list.add(i);
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final indices = _filteredIndices();
    final safePos = indices.isEmpty ? 0 : _pos.clamp(0, indices.length - 1);
    final qIndex = indices.isEmpty ? 0 : indices[safePos];
    final q = widget.result.test.questions[qIndex];
    final chosen = widget.result.selectedAnswers[qIndex];
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text('Solutions • ${widget.result.test.badge}'),
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 12),
                child: LanguageTogglePill(),
              ),
            ],
          ),
          body: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    _tabChip('all', 'All (${widget.result.test.questions.length})'),
                    _tabChip('wrong', 'Wrong (${widget.result.wrongCount})'),
                    _tabChip('skipped', 'Skipped (${widget.result.skippedCount})'),
                    _tabChip('saved', 'Saved'),
                  ],
                ),
              ),
              Expanded(
                child: indices.isEmpty
                    ? const Center(child: Text('No questions in this filter.'))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        children: [
                          Row(
                            children: [
                              Text(
                                'Q. ${qIndex + 1} • ${q.sectionName}',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: chosen == q.correctIndex
                                      ? AppColors.correctTint
                                      : AppColors.wrongTint,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  chosen == null
                                      ? 'Skipped (0)'
                                      : chosen == q.correctIndex
                                          ? 'Correct (+${widget.result.test.positiveMarks})'
                                          : 'Wrong (-${widget.result.test.negativeMarks})',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        color: chosen == q.correctIndex
                                            ? AppColors.correctGreen
                                            : AppColors.wrongCrimson,
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BilingualQuestionText(
                                    bn: q.questionBn,
                                    en: q.questionEn,
                                    language: state.language,
                                  ),
                                  const SizedBox(height: 14),
                                  ...List.generate(4, (i) {
                                    final isCorrect = i == q.correctIndex;
                                    final isUserWrong = chosen == i && !isCorrect;
                                    Color border = AppColors.whisperHairline;
                                    Color bg = Colors.transparent;
                                    if (isCorrect) {
                                      border = AppColors.correctGreen;
                                      bg = AppColors.correctTint;
                                    } else if (isUserWrong) {
                                      border = AppColors.wrongCrimson;
                                      bg = AppColors.wrongTint;
                                    }
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: bg,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: border),
                                      ),
                                      child: Row(
                                        children: [
                                          Text(
                                            '${String.fromCharCode(65 + i)}. ',
                                            style: AppTheme.monoStyle(
                                              size: 13.5,
                                              weight: FontWeight.w700,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              state.language == StudyLanguage.en
                                                  ? q.optionsEn[i]
                                                  : q.optionsBn[i],
                                            ),
                                          ),
                                          if (isCorrect)
                                            const Icon(
                                              Icons.check_circle,
                                              color: AppColors.correctGreen,
                                              size: 18,
                                            ),
                                          if (isUserWrong)
                                            const Icon(
                                              Icons.cancel,
                                              color: AppColors.wrongCrimson,
                                              size: 18,
                                            ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Detailed Bilingual Explanation Card
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Detailed Explanation (ব্যাখ্যা)',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.indigoSoftTint,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          q.sourceTag,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.bengalIndigo,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  BilingualQuestionText(
                                    bn: q.explanationBn,
                                    en: q.explanationEn,
                                    language: state.language,
                                    bnStyle: Theme.of(context).textTheme.bodyLarge,
                                  ),
                                  const SizedBox(height: 14),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute<void>(
                                            builder: (_) => AiSathiScreen(
                                              initialPrompt:
                                                  'Explain this WB exam question clearly with a memory trick:\n${q.questionEn}',
                                            ),
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.auto_awesome),
                                      label: const Text(
                                        'Ask AI Sathi About This Question',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: safePos > 0
                          ? () => setState(() => _pos = safePos - 1)
                          : null,
                      child: const Text('< Previous'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: safePos < indices.length - 1
                          ? () => setState(() => _pos = safePos + 1)
                          : null,
                      child: const Text('Next >'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _tabChip(String key, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == key,
        onSelected: (_) => setState(() {
          _filter = key;
          _pos = 0;
        }),
      ),
    );
  }
}
