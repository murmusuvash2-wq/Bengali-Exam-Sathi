import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/focus_reminder_service.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../shared/widgets.dart';
import 'result_analytics_screen.dart';

class LiveTestScreen extends StatefulWidget {
  final MockTestSummary test;
  final List<int>? onlyIndices;
  final bool isPracticeMode;
  final bool restoreSavedDraft;

  const LiveTestScreen({
    super.key,
    required this.test,
    this.onlyIndices,
    this.isPracticeMode = false,
    this.restoreSavedDraft = false,
  });

  @override
  State<LiveTestScreen> createState() => _LiveTestScreenState();
}

class _LiveTestScreenState extends State<LiveTestScreen> {
  late MockTestSummary _activeTest;
  List<ExamQuestion> _questions = const [];
  final Map<int, int> _selectedAnswers = {};
  final Set<int> _markedForReview = {};
  final Set<int> _visited = {0};
  final Map<int, int> _questionTimeSeconds = {};
  int _currentIndex = 0;
  late int _remainingSeconds;
  late final int _totalSeconds;
  int _elapsedSeconds = 0;
  bool _isLoadingQuestions = false;
  String? _loadError;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _activeTest = widget.test;
    _totalSeconds = widget.test.durationMinutes * 60;
    _remainingSeconds = _totalSeconds;

    if (!widget.isPracticeMode) {
      FocusReminderService.instance.setExamFocusActive(true);
    }

    if (widget.test.questions.isNotEmpty) {
      _initSessionWithQuestions(widget.test);
    } else {
      _isLoadingQuestions = true;
      _loadQuestionsAsync();
    }
  }

  Future<void> _loadQuestionsAsync() async {
    try {
      final loaded = await AppState.instance.ensureTestQuestionsLoaded(widget.test);
      if (!mounted) return;
      if (loaded.questions.isEmpty) {
        setState(() {
          _isLoadingQuestions = false;
          _loadError = 'Questions unavailable right now. Please retry.';
        });
        return;
      }
      setState(() {
        _activeTest = loaded;
        _isLoadingQuestions = false;
        _loadError = null;
        _initSessionWithQuestions(loaded);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingQuestions = false;
        _loadError = 'Network error loading mock paper. Please check connection.';
      });
    }
  }

  void _initSessionWithQuestions(MockTestSummary test) {
    if (widget.onlyIndices != null && widget.onlyIndices!.isNotEmpty) {
      _questions = widget.onlyIndices!
          .where((i) => i < test.questions.length)
          .map((i) => test.questions[i])
          .toList();
    } else {
      _questions = test.questions;
    }

    if (widget.restoreSavedDraft) {
      final draft = AppState.instance.loadDraftFor(test.id);
      if (draft != null) {
        _currentIndex = ((draft['currentIndex'] as num?)?.toInt() ?? 0)
            .clamp(0, (_questions.length - 1).clamp(0, 999));
        _remainingSeconds =
            ((draft['remainingSeconds'] as num?)?.toInt() ?? _totalSeconds)
                .clamp(10, _totalSeconds);
        final rawSel = draft['selectedAnswers'];
        if (rawSel is Map) {
          rawSel.forEach((k, v) {
            final idx = int.tryParse(k.toString());
            final ans = (v as num?)?.toInt();
            if (idx != null && ans != null) _selectedAnswers[idx] = ans;
          });
        }
        final rawMarked = draft['markedForReview'];
        if (rawMarked is List) {
          for (final item in rawMarked) {
            final idx = (item as num?)?.toInt();
            if (idx != null) _markedForReview.add(idx);
          }
        }
        final rawTimes = draft['questionTimeSeconds'];
        if (rawTimes is Map) {
          rawTimes.forEach((k, v) {
            final idx = int.tryParse(k.toString());
            final sec = (v as num?)?.toInt();
            if (idx != null && sec != null) _questionTimeSeconds[idx] = sec;
          });
        }
        _visited.add(_currentIndex);
      }
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      _questionTimeSeconds[_currentIndex] =
          (_questionTimeSeconds[_currentIndex] ?? 0) + 1;
      _elapsedSeconds++;
      if (!widget.isPracticeMode) {
        if (_remainingSeconds <= 1) {
          _submitTest();
        } else {
          setState(() => _remainingSeconds--);
        }
      } else {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    FocusReminderService.instance.setExamFocusActive(false);
    super.dispose();
  }

  String _formatClock(int sec) {
    final hours = sec ~/ 3600;
    final m = ((sec % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$m:$s' : '$m:$s';
  }

  void _jumpTo(int index) {
    setState(() {
      _currentIndex = index;
      _visited.add(index);
    });
  }

  Future<void> _pauseAndExit() async {
    if (!widget.isPracticeMode && _selectedAnswers.isNotEmpty) {
      await AppState.instance.saveTestDraft(
        testId: widget.test.id,
        currentIndex: _currentIndex,
        remainingSeconds: _remainingSeconds,
        selectedAnswers: _selectedAnswers,
        markedForReview: _markedForReview,
        questionTimeSeconds: _questionTimeSeconds,
      );
    }
    if (mounted) {
      await FocusReminderService.instance.setExamFocusActive(false);
      if (mounted) Navigator.pop(context);
    }
  }

  void _openReportDialog(ExamQuestion q) {
    final reasons = [
      'Wrong Answer Key',
      'Bengali / English Typo',
      'Outdated Fact / Syllabus',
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
              Text(
                'Report Question Error (প্রশ্ন রিপোর্ট)',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              ...reasons.map(
                (r) => ListTile(
                  leading: const Icon(Icons.flag_outlined, color: AppColors.wrongCrimson),
                  title: Text(r),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final msg = await AppState.instance.reportQuestionIssue(
                      question: q,
                      reason: r,
                    );
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(msg)),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSubmit() async {
    final answered = _selectedAnswers.length;
    final marked = _markedForReview.length;
    final skipped = (_questions.length - answered).clamp(0, _questions.length);

    final shouldSubmit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Submit Mock Test?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Answered: $answered / ${_questions.length}',
              style: Theme.of(ctx).textTheme.bodyLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Marked for Review: $marked • Skipped: $skipped',
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            if (!widget.isPracticeMode) ...[
              const SizedBox(height: 8),
              Text(
                'Time Remaining: ${_formatClock(_remainingSeconds)}',
                style: AppTheme.monoStyle(
                  size: 13,
                  weight: FontWeight.w700,
                  color: AppColors.primaryFor(ctx),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Resume Test'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Submit Now'),
          ),
        ],
      ),
    );

    if (shouldSubmit == true && mounted) {
      _submitTest();
    }
  }

  void _submitTest() {
    _timer?.cancel();
    FocusReminderService.instance.setExamFocusActive(false);
    if (!widget.isPracticeMode) {
      AppState.instance.clearTestDraft(widget.test.id);
    }
    AppState.instance.recordAnsweredQuestions(_selectedAnswers.length);
    final effectiveTest = MockTestSummary(
      id: _activeTest.id,
      examSlug: _activeTest.examSlug,
      badge: _activeTest.badge,
      title: _activeTest.title,
      testType: _activeTest.testType,
      difficulty: _activeTest.difficulty,
      totalQuestions: _questions.length,
      totalMarks: _activeTest.totalMarks,
      durationMinutes: _activeTest.durationMinutes,
      positiveMarks: _activeTest.positiveMarks,
      negativeMarks: _activeTest.negativeMarks,
      estimatedCutoff: _activeTest.estimatedCutoff,
      questions: _questions,
    );
    final spent = widget.isPracticeMode
        ? _elapsedSeconds.clamp(1, 7200)
        : (_totalSeconds - _remainingSeconds).clamp(1, _totalSeconds);
    final result = TestAttemptResult(
      test: effectiveTest,
      selectedAnswers: Map<int, int>.from(_selectedAnswers),
      markedForReview: Set<int>.from(_markedForReview),
      timeSpentSeconds: spent,
      questionTimeSeconds: Map<int, int>.from(_questionTimeSeconds),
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
    final sectionOrder = <String>[];
    for (final q in _questions) {
      if (!sectionOrder.contains(q.sectionName)) {
        sectionOrder.add(q.sectionName);
      }
    }
    String selectedSection = 'all';

    showAppModalSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final answered = _selectedAnswers.length;
        final marked = _markedForReview.length;
        final notAnswered = _visited.where((i) => !_selectedAnswers.containsKey(i)).length;
        final notVisited = _questions.length - _visited.length;

        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            final visibleIndices = <int>[];
            for (var i = 0; i < _questions.length; i++) {
              if (selectedSection == 'all' ||
                  _questions[i].sectionName == selectedSection) {
                visibleIndices.add(i);
              }
            }

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.85,
                ),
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
                              color: AppColors.primaryFor(ctx),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Close Palette',
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _LegendPill(color: AppColors.correctFor(ctx), label: 'Answered ($answered)'),
                          _LegendPill(color: AppColors.amberFor(ctx), label: 'Marked ($marked)'),
                          _LegendPill(color: AppColors.wrongFor(ctx), label: 'Skipped ($notAnswered)'),
                          _LegendPill(color: AppColors.mutedFor(ctx), label: 'Unvisited ($notVisited)'),
                        ],
                      ),
                      if (sectionOrder.length > 1) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 36,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text('All (${_questions.length})'),
                                  selected: selectedSection == 'all',
                                  onSelected: (_) =>
                                      setModalState(() => selectedSection = 'all'),
                                ),
                              ),
                              ...sectionOrder.map((sec) {
                                final secCount = _questions
                                    .where((q) => q.sectionName == sec)
                                    .length;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(
                                      '${ExamQuestion.formatSectionLabel(sec)} ($secCount)',
                                    ),
                                    selected: selectedSection == sec,
                                    onSelected: (_) =>
                                        setModalState(() => selectedSection = sec),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Flexible(
                        child: GridView.builder(
                          itemCount: visibleIndices.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 5,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 1.3,
                          ),
                          itemBuilder: (_, itemIdx) {
                            final idx = visibleIndices[itemIdx];
                            final isCurrent = idx == _currentIndex;
                            final isAnswered = _selectedAnswers.containsKey(idx);
                            final isMarked = _markedForReview.contains(idx);
                            final isVisited = _visited.contains(idx);

                            Color bg = Theme.of(ctx).scaffoldBackgroundColor;
                            Color fg = AppColors.inkFor(ctx);
                            if (isMarked) {
                              bg = AppColors.saffronTintFor(ctx);
                              fg = AppColors.amberFor(ctx);
                            } else if (isAnswered) {
                              bg = AppColors.correctTintFor(ctx);
                              fg = AppColors.correctFor(ctx);
                            } else if (isVisited) {
                              bg = AppColors.wrongTintFor(ctx);
                              fg = AppColors.wrongFor(ctx);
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
                                        ? AppColors.primaryFor(ctx)
                                        : AppColors.borderFor(ctx),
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
                      ),
                      const SizedBox(height: 14),
                      PrimaryCtaButton(
                        label:
                            'Review & Submit (${_selectedAnswers.length}/${_questions.length})',
                        warmAccent: true,
                        onTap: () {
                          Navigator.pop(ctx);
                          _confirmSubmit();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    if (_isLoadingQuestions || _questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(_activeTest.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _loadError != null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off_rounded, size: 42),
                      const SizedBox(height: 12),
                      Text(_loadError!, textAlign: TextAlign.center),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _isLoadingQuestions = true;
                            _loadError = null;
                          });
                          _loadQuestionsAsync();
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry'),
                      ),
                    ],
                  )
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.tr(
                            '${_activeTest.totalQuestions}টি অফিসিয়াল প্রশ্ন লোড হচ্ছে...',
                            'Loading ${_activeTest.totalQuestions} official questions...',
                          ),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppSkeletonBox(height: 14, width: 120, radius: 7),
                                SizedBox(height: 12),
                                AppSkeletonBox(height: 18, radius: 8),
                                SizedBox(height: 8),
                                AppSkeletonBox(height: 18, width: 220, radius: 8),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const AppSkeletonBox(height: 52, radius: 14),
                        const SizedBox(height: 8),
                        const AppSkeletonBox(height: 52, radius: 14),
                        const SizedBox(height: 8),
                        const AppSkeletonBox(height: 52, radius: 14),
                      ],
                    ),
                  ),
          ),
        ),
      );
    }

    final q = _questions[_currentIndex];
    final sections = _questions.map((e) => e.sectionName).toSet().toList();

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final isBookmarked = state.bookmarkedQuestionIds.contains(q.id);
        final chosen = _selectedAnswers[_currentIndex];

        final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

        final isLowTime = !widget.isPracticeMode && _remainingSeconds <= 300;
        final timerBg = isLowTime
            ? AppColors.wrongTintFor(context)
            : AppColors.indigoTintFor(context);
        final timerFg = isLowTime
            ? AppColors.wrongFor(context)
            : AppColors.primaryFor(context);
        final posLabel = '+${widget.test.positiveForQuestion(q)}';
        final negVal = widget.test.negativeForQuestion(q);
        final negLabel = negVal > 0 ? '-$negVal' : '0 Neg';

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // 1. Clean CBT Exam Header: un-clipped Full Countdown Timer + Language + Submit
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 12, 4),
                  child: Row(
                    children: [
                      Tooltip(
                        message: 'Pause & Save',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: _pauseAndExit,
                          child: const SizedBox(
                            width: 36,
                            height: 36,
                            child: Icon(Icons.pause_circle_outline_rounded, size: 22),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: timerBg,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.timer_outlined, size: 14, color: timerFg),
                            const SizedBox(width: 4),
                            Text(
                              widget.isPracticeMode
                                  ? _formatClock(_elapsedSeconds)
                                  : _formatClock(_remainingSeconds),
                              maxLines: 1,
                              softWrap: false,
                              style: AppTheme.monoStyle(
                                size: 12.5,
                                weight: FontWeight.w700,
                                color: timerFg,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const LanguageTogglePill(),
                                const SizedBox(width: 6),
                                Material(
                                  color: AppColors.bengalIndigo,
                                  borderRadius: BorderRadius.circular(12),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: _confirmSubmit,
                                    child: Container(
                                      height: 36,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      alignment: Alignment.center,
                                      child: const Text(
                                        'Submit',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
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

                // 2. Slim Unified Question Meta Strip (zero overlapping badges)
                Container(
                  margin: const EdgeInsets.fromLTRB(14, 2, 14, 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color ??
                        Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderFor(context)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Text(
                              'Q.${_currentIndex + 1}/${_questions.length}',
                              maxLines: 1,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.indigoTintFor(context),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '$posLabel / $negLabel',
                                    maxLines: 1,
                                    style: AppTheme.monoStyle(
                                      size: 11,
                                      color: AppColors.primaryFor(context),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Tooltip(
                        message: isBookmarked ? 'Remove Bookmark' : 'Bookmark Question',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => state.toggleBookmark(q.id),
                          child: SizedBox(
                            width: 32,
                            height: 34,
                            child: Icon(
                              isBookmarked
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 20,
                              color: isBookmarked
                                  ? AppColors.amberFor(context)
                                  : AppColors.mutedFor(context),
                            ),
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Question Options',
                        padding: EdgeInsets.zero,
                        child: SizedBox(
                          width: 30,
                          height: 34,
                          child: Icon(
                            Icons.more_vert_rounded,
                            size: 20,
                            color: AppColors.mutedFor(context),
                          ),
                        ),
                        onSelected: (value) {
                          if (value == 'font') {
                            state.cycleQuestionFontScale();
                          } else if (value == 'report') {
                            _openReportDialog(q);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'font',
                            child: Row(
                              children: [
                                const Icon(Icons.text_fields_rounded, size: 18),
                                const SizedBox(width: 10),
                                Text(
                                  'Text Size (${(state.questionFontScale * 100).round()}%)',
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'report',
                            child: Row(
                              children: [
                                Icon(Icons.outlined_flag_rounded, size: 18),
                                SizedBox(width: 10),
                                Text('Report Question Error'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: _openPalette,
                        child: Container(
                          height: 34,
                          padding: const EdgeInsets.symmetric(horizontal: 9),
                          decoration: BoxDecoration(
                            color: AppColors.indigoTintFor(context),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.grid_view_rounded,
                                size: 15,
                                color: AppColors.primaryFor(context),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Palette',
                                style: Theme.of(context).textTheme.labelMedium?.copyWith(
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
                ),

                // 3. Section Switcher Bar (Clean Title Case section names)
                if (sections.length > 1) ...[
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      itemCount: sections.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final sec = sections[idx];
                        final active = sec == q.sectionName;
                        return ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(ExamQuestion.formatSectionLabel(sec)),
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
                  const SizedBox(height: 8),
                ],

                // Question Card + MCQ Options (smooth question swap + bilingual display)
                Expanded(
                  child: AnimatedSwitcher(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 160),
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
                                    Expanded(
                                      child: Text(
                                        '${q.topic}${q.format == 'category_2' ? ' • Cat-2 (2M)' : ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(color: AppColors.mutedFor(context)),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Time: ${_questionTimeSeconds[_currentIndex] ?? 0}s',
                                      style: AppTheme.monoStyle(
                                        size: 11.5,
                                        color: AppColors.mutedFor(context),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                BilingualQuestionText(
                                  bn: q.questionBn,
                                  en: q.questionEn,
                                  language: q.effectiveQuestionLanguage(state.language),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        ...List.generate(4, (optIdx) {
                          final isSelected = chosen == optIdx;
                          final showReveal = widget.isPracticeMode && chosen != null;
                          final isCorrectOpt = optIdx == q.correctIndex;
                          final letter = String.fromCharCode(65 + optIdx);

                          Color cardBg = Theme.of(context).cardTheme.color ??
                              Theme.of(context).colorScheme.surface;
                          Color borderCol = AppColors.borderFor(context);
                          Color labelColor = AppColors.inkFor(context);
                          if (showReveal && isCorrectOpt) {
                            cardBg = AppColors.correctTintFor(context);
                            borderCol = AppColors.correctFor(context);
                            labelColor = AppColors.correctFor(context);
                          } else if (showReveal && isSelected && !isCorrectOpt) {
                            cardBg = AppColors.wrongTintFor(context);
                            borderCol = AppColors.wrongFor(context);
                            labelColor = AppColors.wrongFor(context);
                          } else if (isSelected) {
                            cardBg = AppColors.indigoTintFor(context);
                            borderCol = AppColors.primaryFor(context);
                            labelColor = AppColors.primaryFor(context);
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TactileScaleTap(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedAnswers[_currentIndex] = optIdx);
                              },
                              child: AnimatedContainer(
                                duration: reduceMotion
                                    ? Duration.zero
                                    : const Duration(milliseconds: 150),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: cardBg,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: borderCol,
                                    width: (isSelected || (showReveal && isCorrectOpt))
                                        ? 1.8
                                        : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 15,
                                      backgroundColor: (showReveal && isCorrectOpt)
                                          ? AppColors.correctGreen
                                          : (showReveal && isSelected && !isCorrectOpt)
                                              ? AppColors.wrongCrimson
                                              : isSelected
                                                  ? AppColors.bengalIndigo
                                                  : Theme.of(context).scaffoldBackgroundColor,
                                      child: Text(
                                        letter,
                                        style: AppTheme.monoStyle(
                                          size: 13,
                                          weight: FontWeight.w700,
                                          color: (isSelected || (showReveal && isCorrectOpt))
                                              ? Colors.white
                                              : AppColors.inkFor(context),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: BilingualQuestionText(
                                        bn: q.optionsBn[optIdx],
                                        en: q.optionsEn[optIdx],
                                        language: q.effectiveQuestionLanguage(state.language),
                                        bnStyle: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              fontSize: 15.5 * state.questionFontScale,
                                              color: labelColor,
                                              fontWeight: (isSelected || (showReveal && isCorrectOpt))
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                            ),
                                        enStyle: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontSize: 14 * state.questionFontScale,
                                              color: labelColor,
                                            ),
                                      ),
                                    ),
                                    if (showReveal && isCorrectOpt)
                                      Icon(
                                        Icons.check_circle_rounded,
                                        color: AppColors.correctFor(context),
                                      )
                                    else if (showReveal && isSelected && !isCorrectOpt)
                                      Icon(
                                        Icons.cancel_rounded,
                                        color: AppColors.wrongFor(context),
                                      )
                                    else if (isSelected)
                                      Icon(
                                        Icons.check_circle_outline_rounded,
                                        color: AppColors.primaryFor(context),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),

                        // Instant Practice Explanation Card
                        if (widget.isPracticeMode && chosen != null) ...[
                          const SizedBox(height: 4),
                          Card(
                            color: AppColors.correctTintFor(context),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    q.isMathSubject
                                        ? state.tr(
                                            'অঙ্কের শর্টকাট ও ব্যাখ্যা',
                                            'Math Shortcut & Solution',
                                          )
                                        : state.tr(
                                            'মূল ব্যাখ্যা ও তথ্য',
                                            'Solution & Concept',
                                          ),
                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                          color: AppColors.correctFor(context),
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  BilingualQuestionText(
                                    bn: q.explanationBn,
                                    en: q.explanationEn,
                                    language: state.language,
                                    bnStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: AppColors.inkFor(context),
                                          fontSize: 14 * state.questionFontScale,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Sticky Bottom Exam Controls (always clears Android 3-button / gesture bars)
                SafeBottomBar(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: Row(
                      children: [
                      Tooltip(
                        message: 'Previous Question',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: _currentIndex > 0
                              ? () => _jumpTo(_currentIndex - 1)
                              : null,
                          child: Container(
                            width: 42,
                            height: 44,
                            decoration: BoxDecoration(
                              color: _currentIndex > 0
                                  ? AppColors.indigoTintFor(context)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderFor(context)),
                            ),
                            child: Icon(
                              Icons.chevron_left_rounded,
                              size: 24,
                              color: _currentIndex > 0
                                  ? AppColors.primaryFor(context)
                                  : AppColors.mutedFor(context),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          setState(() {
                            if (_markedForReview.contains(_currentIndex)) {
                              _markedForReview.remove(_currentIndex);
                            } else {
                              _markedForReview.add(_currentIndex);
                            }
                          });
                        },
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: _markedForReview.contains(_currentIndex)
                                ? AppColors.saffronTintFor(context)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _markedForReview.contains(_currentIndex)
                                  ? AppColors.amberFor(context)
                                  : AppColors.borderFor(context),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _markedForReview.contains(_currentIndex)
                                    ? Icons.flag_rounded
                                    : Icons.flag_outlined,
                                size: 17,
                                color: AppColors.amberFor(context),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Review',
                                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                      color: AppColors.amberFor(context),
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _selectedAnswers.containsKey(_currentIndex)
                            ? () => setState(() => _selectedAnswers.remove(_currentIndex))
                            : null,
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _selectedAnswers.containsKey(_currentIndex)
                                ? AppColors.wrongTintFor(context)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Clear',
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: _selectedAnswers.containsKey(_currentIndex)
                                      ? AppColors.wrongFor(context)
                                      : AppColors.mutedFor(context),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: PrimaryCtaButton(
                          label: _currentIndex < _questions.length - 1
                              ? 'Save & Next →'
                              : 'Finish Test',
                          warmAccent: _currentIndex >= _questions.length - 1,
                          height: 44,
                          onTap: () {
                            if (_currentIndex < _questions.length - 1) {
                              _jumpTo(_currentIndex + 1);
                            } else {
                              _confirmSubmit();
                            }
                          },
                        ),
                      ),
                    ],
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
        border: Border.all(color: AppColors.borderFor(context)),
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
