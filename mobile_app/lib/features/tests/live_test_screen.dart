import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../shared/widgets.dart';
import 'result_analytics_screen.dart';

class LiveTestScreen extends StatefulWidget {
  final MockTestSummary test;
  final List<int>? onlyIndices;

  const LiveTestScreen({
    super.key,
    required this.test,
    this.onlyIndices,
  });

  @override
  State<LiveTestScreen> createState() => _LiveTestScreenState();
}

class _LiveTestScreenState extends State<LiveTestScreen> {
  late final List<ExamQuestion> _questions;
  final Map<int, int> _selectedAnswers = {};
  final Set<int> _markedForReview = {};
  final Set<int> _visited = {0};
  int _currentIndex = 0;
  late int _remainingSeconds;
  late final int _totalSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.onlyIndices != null && widget.onlyIndices!.isNotEmpty) {
      _questions = widget.onlyIndices!
          .where((i) => i < widget.test.questions.length)
          .map((i) => widget.test.questions[i])
          .toList();
    } else {
      _questions = widget.test.questions;
    }
    _totalSeconds = widget.test.durationMinutes * 60;
    _remainingSeconds = _totalSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        _submitTest();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatClock(int sec) {
    final h = (sec ~/ 3600).toString().padLeft(2, '0');
    final m = ((sec % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void _jumpTo(int index) {
    setState(() {
      _currentIndex = index;
      _visited.add(index);
    });
  }

  void _submitTest() {
    _timer?.cancel();
    AppState.instance.recordAnsweredQuestions(_selectedAnswers.length);
    final effectiveTest = MockTestSummary(
      id: widget.test.id,
      examSlug: widget.test.examSlug,
      badge: widget.test.badge,
      title: widget.test.title,
      testType: widget.test.testType,
      totalQuestions: _questions.length,
      durationMinutes: widget.test.durationMinutes,
      positiveMarks: widget.test.positiveMarks,
      negativeMarks: widget.test.negativeMarks,
      estimatedCutoff: widget.test.estimatedCutoff,
      questions: _questions,
    );
    final result = TestAttemptResult(
      test: effectiveTest,
      selectedAnswers: Map<int, int>.from(_selectedAnswers),
      markedForReview: Set<int>.from(_markedForReview),
      timeSpentSeconds: (_totalSeconds - _remainingSeconds).clamp(1, _totalSeconds),
    );
    AppState.instance.saveTestAttempt(result);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ResultAnalyticsScreen(result: result),
      ),
    );
  }

  void _openPalette() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final answered = _selectedAnswers.length;
        final marked = _markedForReview.length;
        final notAnswered = _visited.where((i) => !_selectedAnswers.containsKey(i)).length;
        final notVisited = _questions.length - _visited.length;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Question Palette',
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                    ),
                    Text(
                      _formatClock(_remainingSeconds),
                      style: AppTheme.monoStyle(
                        size: 13,
                        color: AppColors.bengalIndigo,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _LegendPill(color: AppColors.correctGreen, label: 'Answered ($answered)'),
                    _LegendPill(color: AppColors.saffronAccent, label: 'Marked ($marked)'),
                    _LegendPill(color: AppColors.wrongCrimson, label: 'Skipped ($notAnswered)'),
                    _LegendPill(color: AppColors.slateMuted, label: 'Unvisited ($notVisited)'),
                  ],
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _questions.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.3,
                  ),
                  itemBuilder: (_, idx) {
                    final isCurrent = idx == _currentIndex;
                    final isAnswered = _selectedAnswers.containsKey(idx);
                    final isMarked = _markedForReview.contains(idx);
                    final isVisited = _visited.contains(idx);

                    Color bg = AppColors.scholarCanvas;
                    Color fg = AppColors.charcoalInk;
                    if (isMarked) {
                      bg = AppColors.reviewTint;
                      fg = AppColors.reviewAmber;
                    } else if (isAnswered) {
                      bg = AppColors.correctTint;
                      fg = AppColors.correctGreen;
                    } else if (isVisited) {
                      bg = AppColors.wrongTint;
                      fg = AppColors.wrongCrimson;
                    }

                    return InkWell(
                      onTap: () {
                        Navigator.pop(ctx);
                        _jumpTo(idx);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isCurrent
                                ? AppColors.bengalIndigo
                                : AppColors.whisperHairline,
                            width: isCurrent ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          '${idx + 1}',
                          style: AppTheme.monoStyle(
                            size: 14,
                            weight: FontWeight.w700,
                            color: fg,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _submitTest();
                  },
                  child: Text(
                    'Review & Submit (${_selectedAnswers.length}/${_questions.length})',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final q = _questions[_currentIndex];
    final sections = _questions.map((e) => e.sectionName).toSet().toList();

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final isBookmarked = state.bookmarkedQuestionIds.contains(q.id);
        final chosen = _selectedAnswers[_currentIndex];

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                // Focused Exam Top Bar (zero overflow on 360dp phones)
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 8, 12, 8),
                  child: Row(
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.pause_circle_outline_rounded),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.indigoSoftTint,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.timer_outlined,
                              size: 15,
                              color: AppColors.bengalIndigo,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatClock(_remainingSeconds),
                              style: AppTheme.monoStyle(
                                size: 12.5,
                                weight: FontWeight.w700,
                                color: AppColors.bengalIndigo,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      const LanguageTogglePill(),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => state.toggleBookmark(q.id),
                        icon: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 21,
                          color: isBookmarked ? AppColors.saffronAccent : null,
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(64, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: _submitTest,
                        child: const Text('Submit'),
                      ),
                    ],
                  ),
                ),

                // Question Status Strip + Palette
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Question ${_currentIndex + 1} of ${_questions.length}',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  _MarkBadge(
                                    label: '+${widget.test.positiveMarks}',
                                    bg: AppColors.indigoSoftTint,
                                    fg: AppColors.bengalIndigo,
                                  ),
                                  const SizedBox(width: 6),
                                  _MarkBadge(
                                    label: widget.test.negativeMarks > 0
                                        ? '-${widget.test.negativeMarks}'
                                        : '0 Neg',
                                    bg: AppColors.wrongTint,
                                    fg: AppColors.wrongCrimson,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Spacer(),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 38),
                            ),
                            onPressed: _openPalette,
                            icon: const Icon(Icons.grid_view_rounded, size: 18),
                            label: const Text('Palette'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Section Switcher Bar (Official WBCS / TET section tabs)
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: sections.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      final sec = sections[idx];
                      final active = sec == q.sectionName;
                      return ChoiceChip(
                        label: Text(sec),
                        selected: active,
                        onSelected: (_) {
                          final target = _questions.indexWhere(
                            (item) => item.sectionName == sec,
                          );
                          if (target != -1) _jumpTo(target);
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),

                // Question Card + MCQ Options (smooth question swap + exam-style single-language display)
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    switchInCurve: Curves.easeOutCubic,
                    child: ListView(
                      key: ValueKey('${_currentIndex}_${state.language.index}'),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.saffronSoftTint,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          '● ${q.topic} • ${q.sectionName}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(color: AppColors.reviewAmber),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Q.${_currentIndex + 1}',
                                      style: AppTheme.monoStyle(
                                        size: 12,
                                        color: AppColors.slateMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                BilingualQuestionText(
                                  bn: q.questionBn,
                                  en: q.questionEn,
                                  language: state.language,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        ...List.generate(4, (optIdx) {
                          final isSelected = chosen == optIdx;
                          final letter = String.fromCharCode(65 + optIdx);
                          final text = state.language == StudyLanguage.en
                              ? q.optionsEn[optIdx]
                              : q.optionsBn[optIdx];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TactileScaleTap(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedAnswers[_currentIndex] = optIdx);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.indigoSoftTint
                                      : Theme.of(context).cardTheme.color,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.bengalIndigo
                                        : AppColors.whisperHairline,
                                    width: isSelected ? 1.8 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 15,
                                      backgroundColor: isSelected
                                          ? AppColors.bengalIndigo
                                          : AppColors.scholarCanvas,
                                      child: Text(
                                        letter,
                                        style: AppTheme.monoStyle(
                                          size: 13,
                                          weight: FontWeight.w700,
                                          color: isSelected
                                              ? Colors.white
                                              : AppColors.charcoalInk,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        text,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              color: isSelected
                                                  ? AppColors.bengalIndigo
                                                  : null,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                            ),
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_circle_outline_rounded,
                                        color: AppColors.bengalIndigo,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                // Sticky Bottom Exam Controls
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    border: const Border(
                      top: BorderSide(color: AppColors.whisperHairline),
                    ),
                  ),
                  child: Row(
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: _markedForReview.contains(_currentIndex)
                              ? AppColors.reviewTint
                              : AppColors.saffronSoftTint,
                          foregroundColor: AppColors.reviewAmber,
                          side: BorderSide.none,
                        ),
                        onPressed: () {
                          setState(() {
                            if (_markedForReview.contains(_currentIndex)) {
                              _markedForReview.remove(_currentIndex);
                            } else {
                              _markedForReview.add(_currentIndex);
                            }
                          });
                        },
                        icon: const Icon(Icons.flag_outlined, size: 18),
                        label: const Text('Review'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {
                          setState(() => _selectedAnswers.remove(_currentIndex));
                        },
                        child: const Text('Clear'),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () {
                          if (_currentIndex < _questions.length - 1) {
                            _jumpTo(_currentIndex + 1);
                          } else {
                            _submitTest();
                          }
                        },
                        child: Text(
                          _currentIndex < _questions.length - 1
                              ? 'Save & Next →'
                              : 'Finish Test',
                        ),
                      ),
                    ],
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

class _MarkBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _MarkBadge({
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTheme.monoStyle(size: 11.5, color: fg),
      ),
    );
  }
}

class _LegendPill extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendPill({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.whisperHairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}
