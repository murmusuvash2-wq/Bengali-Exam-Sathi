enum StudyLanguage { bn, en, both }

const List<String> kWbDistricts = [
  'Alipurduar',
  'Bankura',
  'Birbhum',
  'Cooch Behar',
  'Dakshin Dinajpur',
  'Darjeeling',
  'Hooghly',
  'Howrah',
  'Jalpaiguri',
  'Jhargram',
  'Kalimpong',
  'Kolkata',
  'Malda',
  'Murshidabad',
  'Nadia',
  'North 24 Parganas',
  'Paschim Bardhaman',
  'Paschim Medinipur',
  'Purba Bardhaman',
  'Purba Medinipur',
  'Purulia',
  'South 24 Parganas',
  'Uttar Dinajpur',
];

class WbExamPreset {
  final String slug;
  final String titleEn;
  final String titleBn;
  final String subtitle;
  final String conductingBody;
  final int totalQuestions;
  final int? totalMarks;
  final int durationMinutes;
  final double positiveMarks;
  final double negativeMarks;

  const WbExamPreset({
    required this.slug,
    required this.titleEn,
    required this.titleBn,
    required this.subtitle,
    required this.conductingBody,
    required this.totalQuestions,
    this.totalMarks,
    required this.durationMinutes,
    required this.positiveMarks,
    required this.negativeMarks,
  });

  int get effectiveTotalMarks => totalMarks ?? (totalQuestions * positiveMarks).round();

  /// Only WBCS (Mains) & WBPSC Clerkship (Part-II) include an official descriptive paper.
  static bool supportsDescriptiveForSlug(String slug) =>
      slug == 'wbcs-prelims' || slug == 'wbpsc-clerkship';

  bool get hasDescriptiveStage => supportsDescriptiveForSlug(slug);
}

class ExamQuestion {
  final String id;
  final String examSlug;
  final String sectionName;
  final String topic;
  final String format; // multi_statement, match_list, mcq, numerical, pedagogy, category_2
  final String difficulty;
  final String questionBn;
  final String questionEn;
  final List<String> optionsBn;
  final List<String> optionsEn;
  final int correctIndex;
  final String explanationBn;
  final String explanationEn;
  final String sourceTag;

  const ExamQuestion({
    required this.id,
    required this.examSlug,
    required this.sectionName,
    required this.topic,
    required this.format,
    required this.difficulty,
    required this.questionBn,
    required this.questionEn,
    required this.optionsBn,
    required this.optionsEn,
    required this.correctIndex,
    required this.explanationBn,
    required this.explanationEn,
    required this.sourceTag,
  });

  bool get isEnglishSubject {
    final s = sectionName.toLowerCase();
    return s.contains('english');
  }

  bool get isBengaliSubject {
    final s = sectionName.toLowerCase();
    return s.contains('bengali') || s.contains('বাংলা');
  }

  /// English subject papers are always shown in English (question & options),
  /// Bengali L1 papers in Bengali, and bilingual papers respect user toggle.
  StudyLanguage effectiveQuestionLanguage(StudyLanguage userLang) {
    if (isEnglishSubject) return StudyLanguage.en;
    if (isBengaliSubject) return StudyLanguage.bn;
    return userLang;
  }

  bool get isMathSubject {
    final s = sectionName.toLowerCase();
    final t = topic.toLowerCase();
    return s.contains('math') ||
        s.contains('arith') ||
        s.contains('quant') ||
        s.contains('mensuration') ||
        t.contains('math') ||
        t.contains('percentage') ||
        t.contains('profit') ||
        t.contains('ratio') ||
        t.contains('time & work') ||
        t.contains('train') ||
        t.contains('interest') ||
        t.contains('geometry') ||
        t.contains('algebra') ||
        t.contains('hcf');
  }

  /// Converts raw database slugs like `general-studies` or `english-l2`
  /// into readable title labels across CBT chips, charts, and review cards.
  static String formatSectionLabel(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return 'General';
    return cleaned
        .split(RegExp(r'[-_\s]+'))
        .where((w) => w.isNotEmpty)
        .map((w) {
          final lower = w.toLowerCase();
          if (lower == 'gk' ||
              lower == 'evs' ||
              lower == 'cdp' ||
              lower == 'wb' ||
              lower == 'inm' ||
              lower == 'l1' ||
              lower == 'l2' ||
              lower == 'ca') {
            return lower.toUpperCase();
          }
          return '${lower[0].toUpperCase()}${lower.substring(1)}';
        })
        .join(' ');
  }
}

class MockTestSummary {
  final String id;
  final String examSlug;
  final String badge;
  final String title;
  final String testType; // full_mock, pyp, sectional, live_sunday, daily_quiz
  final String difficulty; // easy, moderate, hard
  final int totalQuestions;
  final int? totalMarks;
  final int durationMinutes;
  final double positiveMarks;
  final double negativeMarks;
  final double estimatedCutoff;
  final int? resumeQuestionIndex;
  final List<ExamQuestion> questions;

  const MockTestSummary({
    required this.id,
    required this.examSlug,
    required this.badge,
    required this.title,
    required this.testType,
    this.difficulty = 'moderate',
    required this.totalQuestions,
    this.totalMarks,
    required this.durationMinutes,
    required this.positiveMarks,
    required this.negativeMarks,
    required this.estimatedCutoff,
    this.resumeQuestionIndex,
    required this.questions,
  });

  MockTestSummary copyWith({
    List<ExamQuestion>? questions,
    String? difficulty,
    int? totalQuestions,
    int? totalMarks,
  }) {
    return MockTestSummary(
      id: id,
      examSlug: examSlug,
      badge: badge,
      title: title,
      testType: testType,
      difficulty: difficulty ?? this.difficulty,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      totalMarks: totalMarks ?? this.totalMarks,
      durationMinutes: durationMinutes,
      positiveMarks: positiveMarks,
      negativeMarks: negativeMarks,
      estimatedCutoff: estimatedCutoff,
      resumeQuestionIndex: resumeQuestionIndex,
      questions: questions ?? this.questions,
    );
  }

  int get effectiveTotalMarks => totalMarks ?? (totalQuestions * positiveMarks).round();

  double positiveForQuestion(ExamQuestion q) =>
      q.format == 'category_2' ? 2.0 : positiveMarks;

  double negativeForQuestion(ExamQuestion q) =>
      q.format == 'category_2' ? 0.0 : negativeMarks;
}

class CurrentAffairCapsule {
  final String id;
  final String dateLabel;
  final String title;
  final List<String> bulletsEn;
  final List<String> bulletsBn;

  const CurrentAffairCapsule({
    required this.id,
    required this.dateLabel,
    required this.title,
    required this.bulletsEn,
    required this.bulletsBn,
  });
}

class WbExamAlert {
  final String id;
  final String body;
  final String examSlug;
  final String title;
  final String titleBn;
  final String statusBadge;
  final String summary;
  final String summaryBn;
  final String deadlineLabel;
  final String examDateLabel;
  final String officialUrl;
  final String qualificationEn;
  final String qualificationBn;
  final String vacanciesLabel;
  final String ageLimitLabel;
  final String feeLabel;
  final String selectionEn;
  final String selectionBn;

  const WbExamAlert({
    required this.id,
    required this.body,
    this.examSlug = 'wbcs-prelims',
    required this.title,
    this.titleBn = '',
    required this.statusBadge,
    required this.summary,
    this.summaryBn = '',
    required this.deadlineLabel,
    required this.examDateLabel,
    required this.officialUrl,
    this.qualificationEn = '',
    this.qualificationBn = '',
    this.vacanciesLabel = '',
    this.ageLimitLabel = '',
    this.feeLabel = '',
    this.selectionEn = '',
    this.selectionBn = '',
  });
}

class StudyPdfItem {
  final String id;
  final String title;
  final String sizeLabel;
  final String examTag;
  final bool isSavedOffline;
  final String? fileUrl;

  const StudyPdfItem({
    required this.id,
    required this.title,
    required this.sizeLabel,
    required this.examTag,
    required this.isSavedOffline,
    this.fileUrl,
  });
}

class DescriptivePrompt {
  final String id;
  final String examTag;
  final String typeLabel; // Report, Precis, Letter, Translation
  final String title;
  final int maxMarks;
  final int durationMinutes;
  final String wordLimitHint;
  final String promptText;
  final String formatChecklist;
  final String modelAnswer;

  const DescriptivePrompt({
    required this.id,
    required this.examTag,
    required this.typeLabel,
    required this.title,
    required this.maxMarks,
    required this.durationMinutes,
    required this.wordLimitHint,
    required this.promptText,
    required this.formatChecklist,
    required this.modelAnswer,
  });
}

class MathShortcutChapter {
  final String id;
  final String chapterTitleBn;
  final String chapterTitleEn;
  final String examPatternNote;
  final List<String> shortcuts;
  final String repeatedExample;

  const MathShortcutChapter({
    required this.id,
    required this.chapterTitleBn,
    required this.chapterTitleEn,
    required this.examPatternNote,
    required this.shortcuts,
    required this.repeatedExample,
  });
}

class StaticGkTopic {
  final String id;
  final String category; // Rivers, Festivals, National Parks, GK Pattern
  final String titleBn;
  final String titleEn;
  final List<String> pointsBn;
  final List<String> pointsEn;

  const StaticGkTopic({
    required this.id,
    required this.category,
    required this.titleBn,
    required this.titleEn,
    required this.pointsBn,
    required this.pointsEn,
  });
}

class TestAttemptResult {
  final MockTestSummary test;
  final Map<int, int> selectedAnswers;
  final Set<int> markedForReview;
  final int timeSpentSeconds;
  final Map<int, int> questionTimeSeconds;

  const TestAttemptResult({
    required this.test,
    required this.selectedAnswers,
    required this.markedForReview,
    required this.timeSpentSeconds,
    this.questionTimeSeconds = const {},
  });

  int timeForQuestion(int index) => questionTimeSeconds[index] ?? 0;

  int? get slowestQuestionIndex {
    if (questionTimeSeconds.isEmpty) return null;
    int? maxIdx;
    int maxSec = -1;
    questionTimeSeconds.forEach((idx, sec) {
      if (sec > maxSec) {
        maxSec = sec;
        maxIdx = idx;
      }
    });
    return maxIdx;
  }

  int get correctCount {
    var count = 0;
    selectedAnswers.forEach((idx, chosen) {
      if (idx < test.questions.length &&
          test.questions[idx].correctIndex == chosen) {
        count++;
      }
    });
    return count;
  }

  int get wrongCount {
    var count = 0;
    selectedAnswers.forEach((idx, chosen) {
      if (idx < test.questions.length &&
          test.questions[idx].correctIndex != chosen) {
        count++;
      }
    });
    return count;
  }

  int get skippedCount => test.questions.length - selectedAnswers.length;

  double get score {
    var total = 0.0;
    selectedAnswers.forEach((idx, chosen) {
      if (idx < test.questions.length) {
        final q = test.questions[idx];
        if (q.correctIndex == chosen) {
          total += test.positiveForQuestion(q);
        } else {
          total -= test.negativeForQuestion(q);
        }
      }
    });
    return total;
  }

  double get maxScore {
    var total = 0.0;
    for (final q in test.questions) {
      total += test.positiveForQuestion(q);
    }
    return total;
  }

  double get accuracyPercent {
    final attempted = correctCount + wrongCount;
    if (attempted == 0) return 0;
    return (correctCount / attempted) * 100;
  }

  Map<String, double> get subjectAccuracy {
    final Map<String, List<bool>> grouped = {};
    for (var i = 0; i < test.questions.length; i++) {
      final q = test.questions[i];
      final chosen = selectedAnswers[i];
      grouped.putIfAbsent(q.sectionName, () => []);
      grouped[q.sectionName]!.add(chosen != null && chosen == q.correctIndex);
    }
    return grouped.map((sec, outcomes) {
      final passed = outcomes.where((e) => e).length;
      return MapEntry(sec, (passed / outcomes.length) * 100);
    });
  }

  List<DifficultyBreakdownStat> get difficultyBreakdown {
    final counts = <String, List<int>>{
      'easy': [0, 0, 0],
      'moderate': [0, 0, 0],
      'hard': [0, 0, 0],
    };
    for (var i = 0; i < test.questions.length; i++) {
      final q = test.questions[i];
      final rawTier = q.difficulty.toLowerCase();
      final tier = counts.containsKey(rawTier) ? rawTier : 'moderate';
      counts[tier]![0]++;
      final chosen = selectedAnswers[i];
      if (chosen != null) {
        counts[tier]![1]++;
        if (chosen == q.correctIndex) counts[tier]![2]++;
      }
    }
    return ['easy', 'moderate', 'hard']
        .where((t) => counts[t]![0] > 0)
        .map(
          (t) => DifficultyBreakdownStat(
            tier: t,
            total: counts[t]![0],
            attempted: counts[t]![1],
            correct: counts[t]![2],
          ),
        )
        .toList();
  }
}

class DifficultyBreakdownStat {
  final String tier;
  final int total;
  final int attempted;
  final int correct;

  const DifficultyBreakdownStat({
    required this.tier,
    required this.total,
    required this.attempted,
    required this.correct,
  });

  double get accuracyPercent =>
      attempted == 0 ? 0.0 : (correct / attempted) * 100.0;
}

class LeaderboardEntry {
  final int rank;
  final String name;
  final String district;
  final String examSlug;
  final int totalXp;
  final int streakDays;
  final double accuracyPercent;
  final int testsTaken;
  final bool isCurrentUser;

  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.district,
    required this.examSlug,
    required this.totalXp,
    required this.streakDays,
    required this.accuracyPercent,
    required this.testsTaken,
    this.isCurrentUser = false,
  });

  LeaderboardEntry copyWith({int? rank}) {
    return LeaderboardEntry(
      rank: rank ?? this.rank,
      name: name,
      district: district,
      examSlug: examSlug,
      totalXp: totalXp,
      streakDays: streakDays,
      accuracyPercent: accuracyPercent,
      testsTaken: testsTaken,
      isCurrentUser: isCurrentUser,
    );
  }
}

class DailyStudyStat {
  final String dayLabel;
  final int solvedCount;
  final int goalCount;

  const DailyStudyStat({
    required this.dayLabel,
    required this.solvedCount,
    required this.goalCount,
  });
}

class TopicPerfStat {
  final String topic;
  final String sectionName;
  final int attempts;
  final int correct;
  final int wrong;
  final int skipped;
  final int totalSeconds;
  final int fastWrongCount; // < 20s and wrong (impulsive / negative trap)
  final int slowRightCount; // >= 45s and correct (needs shortcut trick)

  const TopicPerfStat({
    required this.topic,
    required this.sectionName,
    this.attempts = 0,
    this.correct = 0,
    this.wrong = 0,
    this.skipped = 0,
    this.totalSeconds = 0,
    this.fastWrongCount = 0,
    this.slowRightCount = 0,
  });

  int get attemptedCount => correct + wrong;

  double get accuracyPercent =>
      attemptedCount == 0 ? 0.0 : (correct / attemptedCount) * 100.0;

  double get avgSecondsPerQ =>
      attempts == 0 ? 0.0 : totalSeconds / attempts;

  String get speedDiagnosis {
    if (attemptedCount == 0) return 'Unattempted';
    if (fastWrongCount > wrong / 2 && accuracyPercent < 60) {
      return 'Impulsive Trap (<20s)';
    }
    if (avgSecondsPerQ >= 45 && accuracyPercent >= 65) {
      final lowerSec = sectionName.toLowerCase();
      final isMath = lowerSec.contains('math') || lowerSec.contains('arith');
      return isMath ? 'Slow • Needs Shortcut' : 'Slow • Speed Practice';
    }
    if (accuracyPercent < 60) return 'Concept Gap';
    if (avgSecondsPerQ <= 28 && accuracyPercent >= 75) return 'Fast & Strong';
    return 'Steady';
  }

  TopicPerfStat merge({
    required bool isCorrect,
    required bool isWrong,
    required bool isSkipped,
    required int seconds,
  }) {
    final nextFastWrong =
        isWrong && seconds > 0 && seconds < 20 ? fastWrongCount + 1 : fastWrongCount;
    final nextSlowRight =
        isCorrect && seconds >= 45 ? slowRightCount + 1 : slowRightCount;
    return TopicPerfStat(
      topic: topic,
      sectionName: sectionName,
      attempts: attempts + 1,
      correct: correct + (isCorrect ? 1 : 0),
      wrong: wrong + (isWrong ? 1 : 0),
      skipped: skipped + (isSkipped ? 1 : 0),
      totalSeconds: totalSeconds + seconds,
      fastWrongCount: nextFastWrong,
      slowRightCount: nextSlowRight,
    );
  }

  Map<String, dynamic> toJson() => {
        'topic': topic,
        'sectionName': sectionName,
        'attempts': attempts,
        'correct': correct,
        'wrong': wrong,
        'skipped': skipped,
        'totalSeconds': totalSeconds,
        'fastWrongCount': fastWrongCount,
        'slowRightCount': slowRightCount,
      };

  factory TopicPerfStat.fromJson(Map<String, dynamic> json) => TopicPerfStat(
        topic: json['topic'] as String? ?? 'General',
        sectionName: json['sectionName'] as String? ?? 'General',
        attempts: (json['attempts'] as num?)?.toInt() ?? 0,
        correct: (json['correct'] as num?)?.toInt() ?? 0,
        wrong: (json['wrong'] as num?)?.toInt() ?? 0,
        skipped: (json['skipped'] as num?)?.toInt() ?? 0,
        totalSeconds: (json['totalSeconds'] as num?)?.toInt() ?? 0,
        fastWrongCount: (json['fastWrongCount'] as num?)?.toInt() ?? 0,
        slowRightCount: (json['slowRightCount'] as num?)?.toInt() ?? 0,
      );
}

class ExamCutoffRecord {
  final String examSlug;
  final String examLabel;
  final String year;
  final int totalMarks;
  final String genCutoff;
  final String obcCutoff;
  final String scCutoff;
  final String stCutoff;
  final String note;

  const ExamCutoffRecord({
    required this.examSlug,
    required this.examLabel,
    required this.year,
    required this.totalMarks,
    required this.genCutoff,
    required this.obcCutoff,
    required this.scCutoff,
    required this.stCutoff,
    required this.note,
  });
}

class TopicDrillBucket {
  final String examSlug;
  final String sectionName;
  final String topic;
  final int questionCount;

  const TopicDrillBucket({
    required this.examSlug,
    required this.sectionName,
    required this.topic,
    required this.questionCount,
  });
}
