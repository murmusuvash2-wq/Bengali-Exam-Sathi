import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../ai_sathi/ai_sathi_screen.dart';
import '../shared/widgets.dart';
import 'live_test_screen.dart';
import 'solutions_screen.dart';

class ResultAnalyticsScreen extends StatelessWidget {
  final TestAttemptResult result;

  const ResultAnalyticsScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final avgSec = (result.timeSpentSeconds /
            result.test.questions.length.clamp(1, 999))
        .round();
    final subjectEntries = result.subjectAccuracy.entries.toList();
    final wrongIndices = <int>[];
    for (var i = 0; i < result.test.questions.length; i++) {
      final chosen = result.selectedAnswers[i];
      if (chosen != null && chosen != result.test.questions[i].correctIndex) {
        wrongIndices.add(i);
      }
    }

    final maxPossible = result.maxScore.clamp(1, 999);
    final officialMaxMarks = result.test.effectiveTotalMarks.clamp(1, 999);
    final cutoffPercent =
        (result.test.estimatedCutoff / officialMaxMarks).clamp(0.0, 1.0);
    final scorePercent = (result.score / maxPossible) * 100;
    final clearedDelta = scorePercent - (cutoffPercent * 100);
    final slowestIdx = result.slowestQuestionIndex;
    final slowestSec = slowestIdx != null ? result.timeForQuestion(slowestIdx) : 0;
    var fastAccurate = 0;
    var impulsiveWrong = 0;
    var slowQs = 0;
    for (var i = 0; i < result.test.questions.length; i++) {
      final chosen = result.selectedAnswers[i];
      final sec = result.timeForQuestion(i);
      if (sec >= 45) slowQs++;
      if (chosen != null) {
        final ok = chosen == result.test.questions[i].correctIndex;
        if (ok && sec > 0 && sec < 25) fastAccurate++;
        if (!ok && sec > 0 && sec < 20) impulsiveWrong++;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${result.test.badge} Result'),
        actions: [
          IconButton(
            tooltip: 'Copy Score Card',
            icon: const Icon(Icons.share_outlined),
            onPressed: () async {
              final summary =
                  'Bengali Exam Sathi Score Card\n'
                  '${result.test.title}\n'
                  'Score: ${result.score.toStringAsFixed(2)}/${result.maxScore.toStringAsFixed(0)} '
                  '(${result.accuracyPercent.toStringAsFixed(1)}% Accuracy)\n'
                  'Correct: ${result.correctCount} | Wrong: ${result.wrongCount} | Avg: ${avgSec}s/Q';
              await Clipboard.setData(ClipboardData(text: summary));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Score Card copied! WhatsApp বা Telegram-এ পেস্ট করুন।'),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          // Hero Score Card (Single baseline score readout)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Score',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            const SizedBox(height: 4),
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: result.score.toStringAsFixed(2),
                                    style: AppTheme.monoStyle(
                                      size: 30,
                                      weight: FontWeight.w800,
                                      color: AppColors.primaryFor(context),
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' / ${result.maxScore.toStringAsFixed(0)}',
                                    style: AppTheme.monoStyle(
                                      size: 16,
                                      color: AppColors.mutedFor(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.indigoTintFor(context),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'Accuracy ${result.accuracyPercent.toStringAsFixed(1)}%',
                          style: AppTheme.monoStyle(
                            size: 12,
                            color: AppColors.primaryFor(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _StatChip(
                        label: '${result.correctCount} Correct',
                        bg: AppColors.correctTintFor(context),
                        fg: AppColors.correctFor(context),
                      ),
                      _StatChip(
                        label: '${result.wrongCount} Wrong',
                        bg: AppColors.wrongTintFor(context),
                        fg: AppColors.wrongFor(context),
                      ),
                      _StatChip(
                        label: '${result.skippedCount} Skipped',
                        bg: Theme.of(context).scaffoldBackgroundColor,
                        fg: AppColors.mutedFor(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Cutoff & Rank Comparison Strip (wraps cleanly on 360dp phones)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Target Cutoff: ${(cutoffPercent * 100).toStringAsFixed(0)}%',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: clearedDelta >= 0
                              ? AppColors.correctTintFor(context)
                              : AppColors.wrongTintFor(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          clearedDelta >= 0
                              ? '+${clearedDelta.toStringAsFixed(1)}% Above'
                              : '${clearedDelta.toStringAsFixed(1)}% Below',
                          style: AppTheme.monoStyle(
                            size: 11.5,
                            color: clearedDelta >= 0
                                ? AppColors.correctFor(context)
                                : AppColors.wrongFor(context),
                          ),
                        ),
                      ),
                      Text(
                        '$avgSec sec/Q',
                        style: AppTheme.monoStyle(
                          size: 12.5,
                          color: AppColors.mutedFor(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Official pattern target: ${result.test.estimatedCutoff.toStringAsFixed(1)} / $officialMaxMarks marks',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => showCutoffArchiveSheet(
                          context,
                          focusExamSlug: result.test.examSlug,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.indigoTintFor(context),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.leaderboard_outlined,
                                size: 14,
                                color: AppColors.primaryFor(context),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'WB Cutoffs',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: AppColors.primaryFor(context),
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (slowestIdx != null && slowestSec > 0) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Time Analytics: Slowest was Q.${slowestIdx + 1} (${slowestSec}s) • Fast & Accurate: $fastAccurate • Slow (>=45s): $slowQs${impulsiveWrong > 0 ? ' • Fast Wrong (<20s): $impulsiveWrong' : ''}',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Difficulty Breakdown (Easy / Moderate / Hard shown post-exam in Result!)
          if (result.difficultyBreakdown.isNotEmpty) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Difficulty Breakdown',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    ...result.difficultyBreakdown.map((stat) {
                      final label = switch (stat.tier) {
                        'easy' => 'Easy',
                        'hard' => 'Hard',
                        _ => 'Moderate',
                      };
                      final barColor = stat.accuracyPercent >= 70
                          ? AppColors.correctFor(context)
                          : stat.accuracyPercent >= 45
                              ? AppColors.amberFor(context)
                              : AppColors.wrongFor(context);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  label,
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                const Spacer(),
                                Text(
                                  '${stat.correct}/${stat.total} Right • ${stat.accuracyPercent.toStringAsFixed(0)}% Acc',
                                  style: AppTheme.monoStyle(
                                    size: 12,
                                    color: AppColors.mutedFor(context),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: (stat.accuracyPercent / 100).clamp(0.0, 1.0),
                                minHeight: 7,
                                backgroundColor: AppColors.indigoTintFor(context),
                                color: barColor,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Subject Breakdown Chart (`fl_chart`)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Subject Breakdown',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 180,
                    child: BarChart(
                      BarChartData(
                        maxY: 100,
                        borderData: FlBorderData(show: false),
                        gridData: const FlGridData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (val, _) {
                                final idx = val.toInt();
                                if (idx < 0 || idx >= subjectEntries.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: SizedBox(
                                    width: 56,
                                    child: Text(
                                      subjectEntries[idx].key,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 10.5),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: List.generate(subjectEntries.length, (i) {
                          final pct = subjectEntries[i].value;
                          return BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: pct,
                                width: 20,
                                borderRadius: BorderRadius.circular(6),
                                color: pct >= 70
                                    ? AppColors.primaryFor(context)
                                    : AppColors.amberFor(context),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Smart Insight Banner
          Card(
            color: AppColors.saffronTintFor(context),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.reviewAmber,
                    child: Icon(Icons.lightbulb_outline_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          result.wrongCount == 0
                              ? 'Smart Insight: Zero wrong answers! Keep sharpening speed for your target cutoff.'
                              : 'Smart Insight: Review your ${result.wrongCount} wrong answers to recover lost negative marks.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.inkFor(context),
                              ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => AiSathiScreen(
                                  initialMode: 'study_plan',
                                  initialPrompt:
                                      'In ${result.test.title}, my accuracy was ${result.accuracyPercent.toStringAsFixed(0)}%, fast-wrong traps (<20s): $impulsiveWrong, slow questions (>=45s): $slowQs. Suggest a targeted study & speed improvement plan.',
                                ),
                              ),
                            );
                          },
                          child: const Text('Ask AI Study Coach →'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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
                child: wrongIndices.isEmpty
                    ? const OutlinedButton(
                        onPressed: null,
                        child: Text('0 Wrong'),
                      )
                    : TonalActionButton(
                        label: 'Re-Attempt (${wrongIndices.length})',
                        icon: Icons.replay_rounded,
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => LiveTestScreen(
                                test: result.test,
                                onlyIndices: wrongIndices,
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryCtaButton(
                  label: 'View Solutions',
                  icon: Icons.fact_check_outlined,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => SolutionsScreen(result: result),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _StatChip({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
      ),
    );
  }
}
