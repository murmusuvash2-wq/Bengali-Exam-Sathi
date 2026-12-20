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
                          Builder(
                            builder: (_) {
                              final qSec = widget.result.timeForQuestion(qIndex);
                              final speedBg = qSec >= 45
                                  ? AppColors.saffronTintFor(context)
                                  : (qSec > 0 && qSec <= 36)
                                      ? AppColors.correctTintFor(context)
                                      : AppColors.indigoTintFor(context);
                              final speedFg = qSec >= 45
                                  ? AppColors.amberFor(context)
                                  : (qSec > 0 && qSec <= 36)
                                      ? AppColors.correctFor(context)
                                      : AppColors.mutedFor(context);
                              return Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Q. ${qIndex + 1} • ${q.sectionName}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.labelLarge,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: switch (q.difficulty) {
                                        'easy' => AppColors.correctTintFor(context),
                                        'hard' => AppColors.saffronTintFor(context),
                                        _ => AppColors.indigoTintFor(context),
                                      },
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      switch (q.difficulty) {
                                        'easy' => 'Easy',
                                        'hard' => 'Hard',
                                        _ => 'Moderate',
                                      },
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: switch (q.difficulty) {
                                              'easy' => AppColors.correctFor(context),
                                              'hard' => AppColors.amberFor(context),
                                              _ => AppColors.primaryFor(context),
                                            },
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  if (qSec > 0) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: speedBg,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.timer_outlined, size: 13, color: speedFg),
                                          const SizedBox(width: 3),
                                          Text(
                                            '${qSec}s',
                                            style: AppTheme.monoStyle(size: 11.5, color: speedFg),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: chosen == null
                                          ? AppColors.indigoTintFor(context)
                                          : chosen == q.correctIndex
                                              ? AppColors.correctTintFor(context)
                                              : AppColors.wrongTintFor(context),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      chosen == null
                                          ? 'Skipped (0)'
                                          : chosen == q.correctIndex
                                              ? 'Correct (+${widget.result.test.positiveForQuestion(q)})'
                                              : widget.result.test.negativeForQuestion(q) > 0
                                                  ? 'Wrong (-${widget.result.test.negativeForQuestion(q)})'
                                                  : 'Wrong (0 Neg)',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: chosen == null
                                                ? AppColors.mutedFor(context)
                                                : chosen == q.correctIndex
                                                    ? AppColors.correctFor(context)
                                                    : AppColors.wrongFor(context),
                                          ),
                                    ),
                                  ),
                                ],
                              );
                            },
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
                                    language: q.effectiveQuestionLanguage(state.language),
                                  ),
                                  const SizedBox(height: 14),
                                  ...List.generate(4, (i) {
                                    final isCorrect = i == q.correctIndex;
                                    final isUserWrong = chosen == i && !isCorrect;
                                    Color border = AppColors.borderFor(context);
                                    Color bg = Colors.transparent;
                                    if (isCorrect) {
                                      border = AppColors.correctFor(context);
                                      bg = AppColors.correctTintFor(context);
                                    } else if (isUserWrong) {
                                      border = AppColors.wrongFor(context);
                                      bg = AppColors.wrongTintFor(context);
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
                                              color: AppColors.inkFor(context),
                                            ),
                                          ),
                                          Expanded(
                                            child: BilingualQuestionText(
                                              bn: q.optionsBn[i],
                                              en: q.optionsEn[i],
                                              language: q.effectiveQuestionLanguage(state.language),
                                              bnStyle: Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge
                                                  ?.copyWith(
                                                    fontSize: 15,
                                                    color: AppColors.inkFor(context),
                                                  ),
                                              enStyle: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    fontSize: 13.5,
                                                    color: AppColors.mutedFor(context),
                                                  ),
                                            ),
                                          ),
                                          if (isCorrect)
                                            Icon(
                                              Icons.check_circle,
                                              color: AppColors.correctFor(context),
                                              size: 18,
                                            ),
                                          if (isUserWrong)
                                            Icon(
                                              Icons.cancel,
                                              color: AppColors.wrongFor(context),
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
                                      Flexible(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.indigoTintFor(context),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            q.sourceTag,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  fontSize: 11,
                                                  color: AppColors.primaryFor(context),
                                                ),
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
                                  TonalActionButton(
                                    label: q.isMathSubject
                                        ? 'Explain Math Shortcut in AI Sathi'
                                        : 'Explain Concept in AI Sathi',
                                    icon: Icons.auto_awesome_rounded,
                                    onTap: () {
                                      final chosenText = (chosen != null &&
                                              chosen >= 0 &&
                                              chosen < q.optionsEn.length)
                                          ? '\nStudent marked: ${q.optionsEn[chosen]}'
                                          : '';
                                      final correctText = q.correctIndex >= 0 &&
                                              q.correctIndex < q.optionsEn.length
                                          ? '\nCorrect answer: ${q.optionsEn[q.correctIndex]}'
                                          : '';
                                      final instruction = q.isMathSubject
                                          ? 'Solve this WB exam Math question step-by-step with the fastest exam-hall shortcut trick:'
                                          : 'Explain the concept and verified facts behind this WB exam question clearly in Bengali & English (no memory tricks):';
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute<void>(
                                          builder: (_) => AiSathiScreen(
                                            initialPrompt:
                                                '$instruction\n${q.questionEn}$correctText$chosenText',
                                          ),
                                        ),
                                      );
                                    },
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
          bottomNavigationBar: SafeBottomBar(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: safePos > 0
                        ? TonalActionButton(
                            label: 'Previous',
                            icon: Icons.chevron_left_rounded,
                            onTap: () => setState(() => _pos = safePos - 1),
                          )
                        : const OutlinedButton(
                            onPressed: null,
                            child: Text('First Q'),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: safePos < indices.length - 1
                        ? PrimaryCtaButton(
                            label: 'Next Question →',
                            onTap: () => setState(() => _pos = safePos + 1),
                          )
                        : const OutlinedButton(
                            onPressed: null,
                            child: Text('End of List'),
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
