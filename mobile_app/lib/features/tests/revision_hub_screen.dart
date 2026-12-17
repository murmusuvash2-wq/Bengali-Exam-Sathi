import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../shared/widgets.dart';
import 'live_test_screen.dart';
import 'result_analytics_screen.dart';

/// Revision Hub: Wrong Questions Re-Practice, Bookmarked Questions, & Attempt History.
class RevisionHubScreen extends StatelessWidget {
  const RevisionHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final wrongQuestions = state.resolveQuestionsByIds(state.wrongQuestionIds);
        final bookmarkedQuestions =
            state.resolveQuestionsByIds(state.bookmarkedQuestionIds);
        final history = state.attemptHistory;

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Revision & Saved Hub'),
              actions: const [
                Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: LanguageTogglePill(),
                ),
              ],
              bottom: TabBar(
                tabs: [
                  Tab(text: 'Wrong (${wrongQuestions.length})'),
                  Tab(text: 'Saved (${bookmarkedQuestions.length})'),
                  Tab(text: 'History (${history.length})'),
                ],
              ),
            ),
            body: SafeArea(
              top: false,
              child: TabBarView(
                children: [
                  _QuestionBankTab(
                    questions: wrongQuestions,
                    emptyTitle: 'কোনো ভুল প্রশ্ন নেই!',
                    emptySubtitle:
                        'মক টেস্ট দেওয়ার পর ভুল হওয়া প্রশ্নগুলো এখানে স্বয়ংক্রিয়ভাবে জমা হবে যাতে পরে অনুশীলন করতে পারেন।',
                    quizTitle: 'Wrong Questions Revision Drill',
                  ),
                  _QuestionBankTab(
                    questions: bookmarkedQuestions,
                    emptyTitle: 'কোনো প্রশ্ন Bookmark করা নেই',
                    emptySubtitle:
                        'টেস্ট বা সমাধান দেখার সময় উপরের Bookmark আইকনে ট্যাপ করলে প্রশ্ন এখানে সেভ হবে।',
                    quizTitle: 'Saved Bookmarks Revision Quiz',
                  ),
                  _HistoryTab(history: history),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuestionBankTab extends StatelessWidget {
  final List<ExamQuestion> questions;
  final String emptyTitle;
  final String emptySubtitle;
  final String quizTitle;

  const _QuestionBankTab({
    required this.questions,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.quizTitle,
  });

  @override
  Widget build(BuildContext context) {
    if (questions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.bookmarks_outlined, size: 52, color: AppColors.slateMuted),
              const SizedBox(height: 12),
              Text(
                emptyTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                emptySubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    final isEn = AppState.instance.language == StudyLanguage.en;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: ElevatedButton.icon(
            onPressed: () {
              final customTest = MockTestSummary(
                id: 'revision-${DateTime.now().millisecondsSinceEpoch}',
                examSlug: 'wb-special-gk',
                badge: 'REVISION',
                title: quizTitle,
                testType: 'Practice',
                totalQuestions: questions.length,
                durationMinutes: (questions.length * 1.2).ceil().clamp(5, 60),
                positiveMarks: 1.0,
                negativeMarks: 0.25,
                estimatedCutoff: questions.length * 0.7,
                questions: questions,
              );
              Navigator.push(
                context,
                smoothRoute(LiveTestScreen(test: customTest)),
              );
            },
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text('Re-Practice All ${questions.length} Questions'),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
            itemCount: questions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final q = questions[i];
              final isSaved = AppState.instance.bookmarkedQuestionIds.contains(q.id);
              return Card(
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  title: Text(
                    isEn ? q.questionEn : q.questionBn,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text('${q.sectionName} • ${q.topic}'),
                  trailing: IconButton(
                    icon: Icon(
                      isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      color: isSaved ? AppColors.saffronAccent : AppColors.slateMuted,
                    ),
                    onPressed: () => AppState.instance.toggleBookmark(q.id),
                  ),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: BilingualQuestionText(
                        bn: q.questionBn,
                        en: q.questionEn,
                        language: AppState.instance.language,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.correctTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Correct Answer: ${isEn ? q.optionsEn[q.correctIndex] : q.optionsBn[q.correctIndex]}',
                        style: const TextStyle(
                          color: AppColors.correctGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isEn ? q.explanationEn : q.explanationBn,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HistoryTab extends StatelessWidget {
  final List<TestAttemptResult> history;

  const _HistoryTab({required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.history_rounded, size: 52, color: AppColors.slateMuted),
              const SizedBox(height: 12),
              Text(
                'এখনো কোনো মক টেস্ট জমা দেওয়া হয়নি',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Tests ট্যাব থেকে যেকোনো একটি মক টেস্ট সম্পন্ন করলে এখানে স্কোর ও বিশ্লেষণ দেখতে পাবেন।',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: history.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final item = history[i];
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            title: Text(item.test.title),
            subtitle: Text(
              'Score: ${item.score.toStringAsFixed(2)}/${item.maxScore.toStringAsFixed(0)} • '
              'Accuracy: ${item.accuracyPercent.toStringAsFixed(0)}%',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              Navigator.push(
                context,
                smoothRoute(ResultAnalyticsScreen(result: item)),
              );
            },
          ),
        );
      },
    );
  }
}
