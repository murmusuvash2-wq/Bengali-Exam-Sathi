import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import '../../data/models/exam_models.dart';
import '../../data/mock_wb_data.dart';
import '../../data/wb_pyq_bank.dart';

/// Central application state & Supabase live sync connector.
/// Uses live Supabase data when tables are available, falling back seamlessly to offline MockWbData.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  bool _initialized = false;
  bool _checkedUpdateThisSession = false;
  bool _isGuest = false;
  bool _isAdmin = false;
  bool _profileCompleted = false;
  StreamSubscription<AuthState>? _authSub;
  bool _darkMode = false;
  StudyLanguage _language = StudyLanguage.bn;
  String _selectedExamSlug = 'wbcs-prelims';
  String _testsFilterSlug = 'all';
  String _testsTypeFilter = 'all';
  String _testsDifficultyFilter = 'all';
  int _streakDays = 12;
  int _dailyAnswered = 12;
  int _dailyGoal = 20;
  String _userName = 'WB Aspirant';
  String _userDistrict = 'Kolkata';
  int _totalXp = 480;
  List<int> _weeklyDailyCounts = [14, 18, 22, 16, 25, 19, 12];
  double _questionFontScale = 1.0;
  final Map<String, Map<String, dynamic>> _savedTestDrafts = {};
  final Set<String> _bookmarkedQuestionIds = {};
  final Set<String> _wrongQuestionIds = {};
  final Set<String> _completedTestIds = {};
  final Map<String, TopicPerfStat> _topicStats = {};
  final List<TestAttemptResult> _attemptHistory = [];
  final Set<String> _downloadedPdfIds = {'pdf-1', 'pdf-3'};
  final Set<String> _cachedTestIds = {};
  final Map<String, ExamQuestion> _questionCacheById = {};
  final Map<String, String> _examIdBySlug = {};
  final Map<String, String> _slugByExamId = {};
  final Map<String, int> _fullMockOffsetBySlug = {};
  final Map<String, bool> _hasMoreMocksBySlug = {};
  final Map<String, List<String>> _publishedIdsBySlug = {};
  final Map<String, List<TopicDrillBucket>> _topicsCacheBySlug = {};
  final List<String> _recentQuickQuestionIds = [];
  int _syncedTestsCount = 0;
  double? _syncedAvgAccuracy;
  bool _isLoadingMoreMocks = false;
  static const int _fullMockPageSize = 20;
  static const String quickSprintPrefix = 'quick-sprint-';
  static const String topicDrillPrefix = 'topic-drill-';

  List<WbExamPreset> _exams = MockWbData.examPresets;
  List<MockTestSummary> _mockTests = MockWbData.mockTests;
  List<CurrentAffairCapsule> _currentAffairsFeed = [MockWbData.todayCapsule];
  List<WbExamAlert> _alerts = MockWbData.alerts;
  List<StudyPdfItem> _pdfNotes = MockWbData.pdfNotes;

  bool get initialized => _initialized;
  bool get checkedUpdateThisSession => _checkedUpdateThisSession;
  bool get isGuest => _isGuest;
  bool get isAdmin => _isAdmin;
  bool get profileCompleted => _profileCompleted;
  bool get isLoggedIn =>
      _isGuest ||
      (AppConfig.hasSupabase &&
          Supabase.instance.client.auth.currentUser != null);
  bool get needsProfileSetup => !_isGuest && isLoggedIn && !_profileCompleted;
  String? get currentUserEmail => AppConfig.hasSupabase
      ? Supabase.instance.client.auth.currentUser?.email
      : null;
  bool get darkMode => _darkMode;
  StudyLanguage get language => _language;
  String get selectedExamSlug => _selectedExamSlug;
  String get testsFilterSlug => _testsFilterSlug;
  String get testsTypeFilter => _testsTypeFilter;
  String get testsDifficultyFilter => _testsDifficultyFilter;
  int get streakDays => _streakDays;
  int get dailyAnswered => _dailyAnswered;
  int get dailyGoal => _dailyGoal;
  String get userName => _userName;
  String get userDistrict => _userDistrict;
  int get totalXp => _totalXp;
  int get totalMocksCompleted {
    final maxCompleted = _attemptHistory.length > _completedTestIds.length
        ? _attemptHistory.length
        : _completedTestIds.length;
    return _syncedTestsCount > maxCompleted ? _syncedTestsCount : maxCompleted;
  }
  double get questionFontScale => _questionFontScale;
  Set<String> get bookmarkedQuestionIds => _bookmarkedQuestionIds;

  String tr(String bn, String en) =>
      _language == StudyLanguage.en ? en : bn;

  double get readinessPercent {
    final dailyRatio = (_dailyAnswered / _dailyGoal.clamp(1, 500)).clamp(0.0, 1.0);
    final accRatio = (weeklyAccuracyPercent / 100.0).clamp(0.0, 1.0);
    final historyBonus = (_attemptHistory.length * 0.04).clamp(0.0, 0.16);
    return ((0.45 * dailyRatio) + (0.45 * accRatio) + historyBonus).clamp(0.15, 0.99);
  }

  bool hasDraftFor(String testId) => _savedTestDrafts.containsKey(testId);

  int? savedDraftIndexFor(String testId) =>
      (_savedTestDrafts[testId]?['currentIndex'] as num?)?.toInt();

  Map<String, dynamic>? loadDraftFor(String testId) => _savedTestDrafts[testId];
  Set<String> get wrongQuestionIds => _wrongQuestionIds;
  Set<String> get completedTestIds => Set.unmodifiable(_completedTestIds);
  List<TestAttemptResult> get attemptHistory => List.unmodifiable(_attemptHistory);
  Set<String> get downloadedPdfIds => _downloadedPdfIds;

  List<WbExamPreset> get exams => _exams;
  List<MockTestSummary> get mockTests => _mockTests;
  CurrentAffairCapsule get todayCapsule =>
      _currentAffairsFeed.isNotEmpty ? _currentAffairsFeed.first : MockWbData.todayCapsule;
  List<CurrentAffairCapsule> get currentAffairsFeed =>
      List.unmodifiable(_currentAffairsFeed);
  List<WbExamAlert> get alerts => _alerts;
  List<StudyPdfItem> get pdfNotes => _pdfNotes;

  bool isTestCompleted(String testId) => _completedTestIds.contains(testId);
  bool isTestCachedOffline(String testId) {
    if (_cachedTestIds.contains(testId)) return true;
    final found = _mockTests.where((m) => m.id == testId);
    return found.isNotEmpty && found.first.questions.isNotEmpty;
  }

  TestAttemptResult? latestAttemptFor(String testId) {
    for (final a in _attemptHistory) {
      if (a.test.id == testId) return a;
    }
    return null;
  }

  /// Sequential lock applies ONLY to Full Mocks (`testType == 'full_mock'`) per exam;
  /// PYQ sets, Sectional sprints, and Daily Current Affairs quizzes stay unlocked.
  MockTestSummary? prerequisiteMockFor(MockTestSummary test) {
    if (test.testType != 'full_mock') return null;
    final ordered = _mockTests
        .where((t) => t.examSlug == test.examSlug && t.testType == 'full_mock')
        .toList()
      ..sort((a, b) => a.title.compareTo(b.title));
    final idx = ordered.indexWhere((t) => t.id == test.id);
    if (idx <= 0) return null;
    final prev = ordered[idx - 1];
    return _completedTestIds.contains(prev.id) ? null : prev;
  }

  bool isTestLocked(MockTestSummary test) => prerequisiteMockFor(test) != null;

  MockTestSummary get dailySpeedQuizTest {
    final dailyList = _mockTests
        .where((t) => t.testType == 'daily_quiz')
        .toList()
      ..sort((a, b) => b.title.compareTo(a.title));
    if (dailyList.isNotEmpty) return dailyList.first;
    return _mockTests.firstWhere(
      (t) => t.examSlug == _selectedExamSlug && !isTestLocked(t),
      orElse: () => _mockTests.first,
    );
  }

  /// Generates a fresh 5-minute 10-question quick mock descriptor for the selected exam.
  /// Every call uses a unique sprint ID so `ensureTestQuestionsLoaded` fetches 10 new,
  /// non-repeating randomized questions instead of serving the same fixed quiz.
  MockTestSummary createFreshQuickMock({String? examSlug}) {
    final slug = examSlug ?? _selectedExamSlug;
    final preset = _exams.firstWhere(
      (e) => e.slug == slug,
      orElse: () => activePreset,
    );
    return MockTestSummary(
      id: '$quickSprintPrefix$slug-${DateTime.now().microsecondsSinceEpoch}',
      examSlug: slug,
      badge: '5-Min Quick Mock',
      title: '${preset.titleEn} • 10-Q Speed Quiz',
      testType: 'daily_quiz',
      difficulty: 'moderate',
      totalQuestions: 10,
      durationMinutes: 5,
      positiveMarks: preset.positiveMarks,
      negativeMarks: preset.negativeMarks,
      estimatedCutoff: 6.5,
      questions: const [],
    );
  }

  /// Creates an on-demand chapter/topic drill test (`topic-drill-` prefix) of up to 15 Qs.
  MockTestSummary createTopicDrillMock({
    required String examSlug,
    required String sectionName,
    required String topic,
    int questionCount = 15,
  }) {
    final preset = _exams.firstWhere(
      (e) => e.slug == examSlug,
      orElse: () => activePreset,
    );
    final safeCount = questionCount.clamp(1, 20);
    return MockTestSummary(
      id: '$topicDrillPrefix$examSlug::${Uri.encodeComponent(topic)}::${DateTime.now().microsecondsSinceEpoch}',
      examSlug: examSlug,
      badge: sectionName,
      title: '$topic • Topic Drill',
      testType: 'sectional',
      difficulty: 'moderate',
      totalQuestions: safeCount,
      durationMinutes: (safeCount * 0.8).ceil().clamp(5, 20),
      positiveMarks: preset.positiveMarks,
      negativeMarks: preset.negativeMarks,
      estimatedCutoff: (safeCount * 0.65),
      questions: const [],
    );
  }

  /// Lists subject/chapter topic buckets for [examSlug] using live Supabase bank or offline fallback.
  Future<List<TopicDrillBucket>> fetchTopicsForExam(String examSlug) async {
    final cached = _topicsCacheBySlug[examSlug];
    if (cached != null && cached.isNotEmpty) return cached;

    final Map<String, ({String section, String topic, int count})> counts = {};

    if (AppConfig.hasSupabase) {
      try {
        final client = Supabase.instance.client;
        final rows = <dynamic>[];
        final page0 = await client
            .from('questions')
            .select('section_slug, topic')
            .eq('exam_slug', examSlug)
            .eq('status', 'published')
            .range(0, 999);
        rows.addAll(page0);
        if (page0.length >= 1000) {
          final page1 = await client
              .from('questions')
              .select('section_slug, topic')
              .eq('exam_slug', examSlug)
              .eq('status', 'published')
              .range(1000, 1999);
          rows.addAll(page1);
        }
        for (final raw in rows) {
          final row = raw as Map<String, dynamic>;
          final topic = (row['topic'] as String?)?.trim() ?? '';
          if (topic.isEmpty) continue;
          final sec = ExamQuestion.formatSectionLabel(
            row['section_slug'] as String? ?? 'General',
          );
          final key = '$sec::$topic';
          final prev = counts[key];
          counts[key] = (
            section: sec,
            topic: topic,
            count: (prev?.count ?? 0) + 1,
          );
        }
      } catch (_) {}
    }

    if (counts.isEmpty) {
      final seenIds = <String>{};
      final offlineList = <ExamQuestion>[
        ..._questionCacheById.values,
        for (final m in _mockTests) ...m.questions,
        for (final m in MockWbData.mockTests) ...m.questions,
      ];
      for (final q in offlineList) {
        if (q.examSlug != examSlug || !seenIds.add(q.id)) continue;
        final key = '${q.sectionName}::${q.topic}';
        final prev = counts[key];
        counts[key] = (
          section: q.sectionName,
          topic: q.topic,
          count: (prev?.count ?? 0) + 1,
        );
      }
    }

    final result = counts.values
        .map(
          (e) => TopicDrillBucket(
            examSlug: examSlug,
            sectionName: e.section,
            topic: e.topic,
            questionCount: e.count,
          ),
        )
        .toList()
      ..sort((a, b) => b.questionCount.compareTo(a.questionCount));

    if (result.isNotEmpty) {
      _topicsCacheBySlug[examSlug] = result;
    }
    return result;
  }

  List<DailyStudyStat> get weeklyDailyStats {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return List.generate(7, (i) {
      final count = i < _weeklyDailyCounts.length ? _weeklyDailyCounts[i] : 0;
      return DailyStudyStat(
        dayLabel: labels[i],
        solvedCount: count,
        goalCount: _dailyGoal,
      );
    });
  }

  int get weeklySolvedTotal =>
      _weeklyDailyCounts.fold(0, (sum, val) => sum + val);

  double get weeklyAccuracyPercent {
    if (_attemptHistory.isEmpty) return _syncedAvgAccuracy ?? 74.0;
    final sum = _attemptHistory.fold<double>(
      0,
      (acc, r) => acc + r.accuracyPercent,
    );
    return sum / _attemptHistory.length;
  }

  String get weeklyGrade {
    final acc = weeklyAccuracyPercent;
    if (acc >= 85) return 'A+';
    if (acc >= 75) return 'A';
    if (acc >= 60) return 'B+';
    return 'B';
  }

  Map<String, double> get subjectMasteryMap {
    if (_attemptHistory.isEmpty) {
      return {
        'WB Geography': 82,
        'Indian History': 76,
        'Arithmetic': 64,
        'Polity & Economy': 71,
        'Current Affairs': 79,
      };
    }
    final Map<String, List<double>> grouped = {};
    for (final attempt in _attemptHistory) {
      attempt.subjectAccuracy.forEach((sec, pct) {
        grouped.putIfAbsent(sec, () => []).add(pct);
      });
    }
    return grouped.map((sec, list) {
      final avg = list.reduce((a, b) => a + b) / list.length;
      return MapEntry(sec, avg);
    });
  }

  bool get hasLiveTopicStats => _topicStats.isNotEmpty;

  List<TopicPerfStat> get topicStatsList => _topicStats.values.toList();

  List<TopicPerfStat> get weakestTopics {
    final list = _topicStats.values.where((s) => s.attemptedCount > 0).toList()
      ..sort((a, b) => a.accuracyPercent.compareTo(b.accuracyPercent));
    return list;
  }

  List<TopicPerfStat> get slowestTopics {
    final list = _topicStats.values.where((s) => s.attempts > 0).toList()
      ..sort((a, b) => b.avgSecondsPerQ.compareTo(a.avgSecondsPerQ));
    return list;
  }

  List<TopicPerfStat> get fastestTopics {
    final list = _topicStats.values.where((s) => s.attemptedCount > 0).toList()
      ..sort((a, b) => a.avgSecondsPerQ.compareTo(b.avgSecondsPerQ));
    return list;
  }

  List<TopicPerfStat> get impulsiveTrapTopics => _topicStats.values
      .where((s) => s.fastWrongCount > 0)
      .toList()
    ..sort((a, b) => b.fastWrongCount.compareTo(a.fastWrongCount));

  Map<String, dynamic> buildCoachTelemetryPayload() {
    final subjects = subjectMasteryMap.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return {
      'targetExam': activePreset.titleEn,
      'conductingBody': activePreset.conductingBody,
      'dailyGoalQs': _dailyGoal,
      'dailyAnsweredQs': _dailyAnswered,
      'streakDays': _streakDays,
      'totalXp': _totalXp,
      'overallAccuracyPercent': double.parse(weeklyAccuracyPercent.toStringAsFixed(1)),
      'testsCompleted': _completedTestIds.length,
      'weakestSubjects': subjects
          .take(3)
          .map((e) => {'subject': e.key, 'accuracyPercent': e.value.round()})
          .toList(),
      'weakestTopics': weakestTopics
          .take(5)
          .map((t) => {
                'topic': t.topic,
                'section': t.sectionName,
                'accuracyPercent': t.accuracyPercent.round(),
                'avgSecPerQ': t.avgSecondsPerQ.round(),
                'diagnosis': t.speedDiagnosis,
              })
          .toList(),
      'slowestTopics': slowestTopics
          .take(4)
          .map((t) => {
                'topic': t.topic,
                'section': t.sectionName,
                'avgSecPerQ': t.avgSecondsPerQ.round(),
                'accuracyPercent': t.accuracyPercent.round(),
              })
          .toList(),
      'fastestTopics': fastestTopics
          .take(3)
          .map((t) => {
                'topic': t.topic,
                'section': t.sectionName,
                'avgSecPerQ': t.avgSecondsPerQ.round(),
                'accuracyPercent': t.accuracyPercent.round(),
              })
          .toList(),
      'impulsiveWrongCount': _topicStats.values
          .fold<int>(0, (sum, t) => sum + t.fastWrongCount),
    };
  }

  WbExamPreset get activePreset => _exams.firstWhere(
        (e) => e.slug == _selectedExamSlug,
        orElse: () => _exams.first,
      );

  bool get activeExamHasDescriptive =>
      WbExamPreset.supportsDescriptiveForSlug(_selectedExamSlug);

  void markUpdateChecked() {
    _checkedUpdateThisSession = true;
  }

  Future<void> init() async {
    if (_initialized) return;
    if (AppConfig.hasSupabase) {
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        anonKey: AppConfig.supabaseAnonKey,
      );
    }
    final prefs = await SharedPreferences.getInstance();
    _darkMode = prefs.getBool('dark_mode') ?? false;
    _selectedExamSlug = prefs.getString('target_exam') ?? 'wbcs-prelims';
    _isGuest = prefs.getBool('is_guest') ?? false;
    _profileCompleted = prefs.getBool('profile_completed') ?? false;
    final langIdx = prefs.getInt('study_lang_v2') ?? StudyLanguage.bn.index;
    final parsedLang = StudyLanguage.values[langIdx.clamp(0, 2)];
    _language =
        parsedLang == StudyLanguage.en ? StudyLanguage.en : StudyLanguage.bn;
    _streakDays = prefs.getInt('streak_days') ?? 12;
    _dailyAnswered = prefs.getInt('daily_answered') ?? 12;
    _dailyGoal = prefs.getInt('daily_goal') ?? 20;
    _userName = prefs.getString('user_name') ?? 'WB Aspirant';
    _userDistrict = prefs.getString('user_district') ?? 'Kolkata';
    _totalXp = prefs.getInt('total_xp') ?? 480;
    final savedCounts = prefs.getStringList('weekly_daily_counts');
    if (savedCounts != null && savedCounts.length == 7) {
      _weeklyDailyCounts =
          savedCounts.map((e) => int.tryParse(e) ?? 0).toList();
    }
    _bookmarkedQuestionIds.addAll(prefs.getStringList('bookmarked_q_ids') ?? []);
    _wrongQuestionIds.addAll(prefs.getStringList('wrong_q_ids') ?? []);
    _completedTestIds.addAll(prefs.getStringList('completed_test_ids') ?? []);
    _recentQuickQuestionIds
      ..clear()
      ..addAll(prefs.getStringList('recent_quick_q_ids') ?? []);
    _questionFontScale = prefs.getDouble('q_font_scale') ?? 1.0;
    final rawDrafts = prefs.getString('active_test_drafts');
    if (rawDrafts != null && rawDrafts.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawDrafts) as Map<String, dynamic>;
        decoded.forEach((k, v) {
          if (v is Map<String, dynamic>) {
            _savedTestDrafts[k] = v;
          }
        });
      } catch (_) {}
    }
    final rawTopicStats = prefs.getString('topic_perf_stats');
    if (rawTopicStats != null && rawTopicStats.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawTopicStats) as Map<String, dynamic>;
        decoded.forEach((k, v) {
          if (v is Map<String, dynamic>) {
            _topicStats[k] = TopicPerfStat.fromJson(v);
          }
        });
      } catch (_) {}
    }
    _initialized = true;
    notifyListeners();

    if (AppConfig.hasSupabase) {
      _attachAuthListener();
      if (Supabase.instance.client.auth.currentUser != null) {
        unawaited(_syncLocalProgressAfterLogin(refreshCatalog: false));
      }
      // Sync live Supabase catalog in background so startup opens immediately.
      unawaited(refreshLiveContent());
    }
  }

  void _attachAuthListener() {
    _authSub?.cancel();
    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      if (event == AuthChangeEvent.signedIn && data.session != null) {
        _isGuest = false;
        unawaited(_syncLocalProgressAfterLogin());
      } else if (event == AuthChangeEvent.signedOut) {
        _isGuest = false;
        _isAdmin = false;
        notifyListeners();
      }
    });
  }

  ExamQuestion _parseExamQuestion(Map<String, dynamic> q) {
    final optsBn = List<String>.from(q['options_bn'] as List? ?? []);
    final optsEn = List<String>.from(q['options_en'] as List? ?? []);
    final parsed = ExamQuestion(
      id: q['id'].toString(),
      examSlug: q['exam_slug'] as String? ?? 'wbcs-prelims',
      sectionName: ExamQuestion.formatSectionLabel(
        q['section_slug'] as String? ?? 'General',
      ),
      topic: q['topic'] as String? ?? 'WB Exam',
      format: q['question_format'] as String? ?? 'mcq',
      difficulty: q['difficulty'] as String? ?? 'moderate',
      questionBn: q['question_bn'] as String? ?? '',
      questionEn: q['question_en'] as String? ?? '',
      optionsBn: optsBn.length == 4 ? optsBn : const ['A', 'B', 'C', 'D'],
      optionsEn: optsEn.length == 4 ? optsEn : const ['A', 'B', 'C', 'D'],
      correctIndex: (q['correct_index'] as num?)?.toInt() ?? 0,
      explanationBn: q['explanation_bn'] as String? ?? '',
      explanationEn: q['explanation_en'] as String? ?? '',
      sourceTag: q['source_tag'] as String? ?? 'WBPSC Standard',
    );
    _questionCacheById[parsed.id] = parsed;
    return parsed;
  }

  Map<String, dynamic> _questionToJson(ExamQuestion q) => {
        'id': q.id,
        'exam_slug': q.examSlug,
        'section_slug': q.sectionName,
        'topic': q.topic,
        'question_format': q.format,
        'difficulty': q.difficulty,
        'question_bn': q.questionBn,
        'question_en': q.questionEn,
        'options_bn': q.optionsBn,
        'options_en': q.optionsEn,
        'correct_index': q.correctIndex,
        'explanation_bn': q.explanationBn,
        'explanation_en': q.explanationEn,
        'source_tag': q.sourceTag,
      };

  /// Fetches and caches questions for a single mock test on demand so scaling to 180+
  /// mocks (22,000+ questions) avoids startup latency and PostgREST's 1,000-row cap.
  Future<MockTestSummary> ensureTestQuestionsLoaded(MockTestSummary test) async {
    if (test.id.startsWith(quickSprintPrefix) && test.questions.isEmpty) {
      final loaded = await _loadFreshQuickSprintQuestions(test);
      return test.copyWith(
        totalQuestions: loaded.length,
        questions: loaded,
      );
    }
    if (test.id.startsWith(topicDrillPrefix) && test.questions.isEmpty) {
      final loaded = await _loadTopicDrillQuestions(test);
      return test.copyWith(
        totalQuestions: loaded.length,
        questions: loaded,
      );
    }

    if (test.questions.isNotEmpty) {
      for (final q in test.questions) {
        _questionCacheById[q.id] = q;
      }
      return test;
    }

    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'cached_mock_qs_${test.id}';
    List<ExamQuestion> loaded = [];

    if (AppConfig.hasSupabase) {
      try {
        final client = Supabase.instance.client;
        final linkRows = await client
            .from('mock_test_questions')
            .select('question_order, questions(*)')
            .eq('mock_test_id', test.id)
            .order('question_order');

        for (final row in linkRows) {
          final qMap = row['questions'];
          if (qMap is Map<String, dynamic>) {
            loaded.add(_parseExamQuestion(qMap));
          }
        }

        if (loaded.isEmpty) {
          final qRows = await client
              .from('questions')
              .select()
              .eq('exam_slug', test.examSlug)
              .eq('status', 'published')
              .limit(test.totalQuestions.clamp(1, 250));
          loaded = qRows.map(_parseExamQuestion).toList();
        }

        if (loaded.isNotEmpty) {
          _cachedTestIds.add(test.id);
          await prefs.setString(
            cacheKey,
            jsonEncode(loaded.map(_questionToJson).toList()),
          );
        }
      } catch (_) {
        // Fall back to local cache / offline bundle below
      }
    }

    if (loaded.isEmpty) {
      final rawCached = prefs.getString(cacheKey);
      if (rawCached != null && rawCached.isNotEmpty) {
        try {
          final decoded = jsonDecode(rawCached) as List<dynamic>;
          loaded = decoded
              .whereType<Map<String, dynamic>>()
              .map(_parseExamQuestion)
              .toList();
          if (loaded.isNotEmpty) _cachedTestIds.add(test.id);
        } catch (_) {}
      }
    }

    if (loaded.isEmpty) {
      final offlineFallback = MockWbData.mockTests.firstWhere(
        (m) =>
            m.title.toLowerCase() == test.title.toLowerCase() ||
            m.examSlug == test.examSlug,
        orElse: () => MockWbData.mockTests.first,
      );
      loaded = offlineFallback.questions;
    }

    final updated = test.copyWith(questions: loaded);
    final idx = _mockTests.indexWhere((m) => m.id == test.id);
    if (idx >= 0) {
      _mockTests[idx] = updated;
      notifyListeners();
    }
    return updated;
  }

  Future<List<ExamQuestion>> _loadFreshQuickSprintQuestions(
    MockTestSummary test,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final targetCount = test.totalQuestions.clamp(1, 20);
    final rng = Random();
    List<ExamQuestion> loaded = [];

    if (AppConfig.hasSupabase) {
      try {
        final client = Supabase.instance.client;
        var allIds = _publishedIdsBySlug[test.examSlug];
        if (allIds == null || allIds.isEmpty) {
          final collected = <String>[];
          final page0 = await client
              .from('questions')
              .select('id')
              .eq('exam_slug', test.examSlug)
              .eq('status', 'published')
              .range(0, 999);
          for (final row in page0) {
            final id = row['id']?.toString();
            if (id != null && id.isNotEmpty) collected.add(id);
          }
          if (page0.length >= 1000) {
            final page1 = await client
                .from('questions')
                .select('id')
                .eq('exam_slug', test.examSlug)
                .eq('status', 'published')
                .range(1000, 1999);
            for (final row in page1) {
              final id = row['id']?.toString();
              if (id != null && id.isNotEmpty) collected.add(id);
            }
          }
          allIds = collected;
          if (allIds.isNotEmpty) {
            _publishedIdsBySlug[test.examSlug] = allIds;
          }
        }

        if (allIds.isNotEmpty) {
          final recentSet = _recentQuickQuestionIds.toSet();
          var candidates =
              allIds.where((id) => !recentSet.contains(id)).toList();
          if (candidates.length < targetCount) {
            final allSet = allIds.toSet();
            _recentQuickQuestionIds.removeWhere(allSet.contains);
            candidates = List<String>.from(allIds);
          }
          candidates.shuffle(rng);
          final pickedIds = candidates.take(targetCount).toList();
          final qRows = await client
              .from('questions')
              .select()
              .inFilter('id', pickedIds);
          loaded = qRows.map(_parseExamQuestion).toList()..shuffle(rng);
        }
      } catch (_) {
        // Fall through to offline randomized pool
      }
    }

    if (loaded.isEmpty) {
      final poolById = <String, ExamQuestion>{};
      for (final q in _questionCacheById.values) {
        if (q.examSlug == test.examSlug) poolById[q.id] = q;
      }
      for (final m in _mockTests) {
        if (m.examSlug == test.examSlug) {
          for (final q in m.questions) {
            poolById[q.id] = q;
          }
        }
      }
      for (final m in MockWbData.mockTests) {
        if (m.examSlug == test.examSlug) {
          for (final q in m.questions) {
            poolById[q.id] = q;
          }
        }
      }
      // If exam offline pool has fewer than targetCount questions, pad from general WB pool.
      if (poolById.length < targetCount) {
        for (final m in MockWbData.mockTests) {
          for (final q in m.questions) {
            poolById.putIfAbsent(q.id, () => q);
          }
        }
      }

      final allPool = poolById.values.toList();
      final recentSet = _recentQuickQuestionIds.toSet();
      var fresh = allPool.where((q) => !recentSet.contains(q.id)).toList();
      if (fresh.length < targetCount) {
        final poolIds = poolById.keys.toSet();
        _recentQuickQuestionIds.removeWhere(poolIds.contains);
        fresh = List<ExamQuestion>.from(allPool);
      }
      fresh.shuffle(rng);
      loaded = fresh.take(targetCount).toList();
    }

    for (final q in loaded) {
      _questionCacheById[q.id] = q;
      _recentQuickQuestionIds.remove(q.id);
      _recentQuickQuestionIds.add(q.id);
    }
    if (_recentQuickQuestionIds.length > 300) {
      _recentQuickQuestionIds.removeRange(
        0,
        _recentQuickQuestionIds.length - 300,
      );
    }
    await prefs.setStringList('recent_quick_q_ids', _recentQuickQuestionIds);
    return loaded;
  }

  bool get isLoadingMoreMocks => _isLoadingMoreMocks;
  bool hasMoreMocksFor(String slug) => _hasMoreMocksBySlug[slug] ?? false;

  Future<List<ExamQuestion>> _loadTopicDrillQuestions(
    MockTestSummary test,
  ) async {
    final parts = test.id.substring(topicDrillPrefix.length).split('::');
    final topic = parts.length >= 2 ? Uri.decodeComponent(parts[1]) : '';
    final targetCount = test.totalQuestions.clamp(1, 20);
    final rng = Random();
    List<ExamQuestion> loaded = [];

    if (AppConfig.hasSupabase && topic.isNotEmpty) {
      try {
        final rows = await Supabase.instance.client
            .from('questions')
            .select()
            .eq('exam_slug', test.examSlug)
            .eq('topic', topic)
            .eq('status', 'published')
            .limit(40);
        loaded = rows.map(_parseExamQuestion).toList()..shuffle(rng);
        if (loaded.length > targetCount) {
          loaded = loaded.take(targetCount).toList();
        }
      } catch (_) {}
    }

    if (loaded.isEmpty) {
      final poolById = <String, ExamQuestion>{};
      for (final q in [
        ..._questionCacheById.values,
        for (final m in _mockTests) ...m.questions,
        for (final m in MockWbData.mockTests) ...m.questions,
      ]) {
        if (q.examSlug == test.examSlug &&
            (topic.isEmpty || q.topic.toLowerCase() == topic.toLowerCase())) {
          poolById[q.id] = q;
        }
      }
      loaded = poolById.values.toList()..shuffle(rng);
      if (loaded.length > targetCount) {
        loaded = loaded.take(targetCount).toList();
      }
    }
    return loaded;
  }

  MockTestSummary _parseMockRow(Map<String, dynamic> t, List<ExamQuestion> cachedQs) {
    final testId = t['id'].toString();
    final slug = _slugByExamId[t['exam_id']] ?? 'wbcs-prelims';
    final rawTitle = (t['title_en'] as String? ?? 'WB Mock Test')
        .replaceAll(' (Official Pattern)', '')
        .replaceAll('Official Pattern ', '')
        .replaceAll('Full Pattern ', '')
        .trim();
    return MockTestSummary(
      id: testId,
      examSlug: slug,
      badge: slug.toUpperCase(),
      title: rawTitle,
      testType: t['test_type'] as String? ?? 'full_mock',
      difficulty: t['difficulty'] as String? ?? 'moderate',
      totalQuestions: (t['total_questions'] as num?)?.toInt() ?? 100,
      totalMarks: (t['total_marks'] as num?)?.toInt() ??
          (slug == 'anm-gnm' ? 115 : null),
      durationMinutes: (t['duration_minutes'] as num?)?.toInt() ?? 90,
      positiveMarks: (t['positive_marks'] as num?)?.toDouble() ?? 1.0,
      negativeMarks: (t['negative_marks'] as num?)?.toDouble() ?? 0.25,
      estimatedCutoff: (t['estimated_cutoff'] as num?)?.toDouble() ?? 60.0,
      questions: cachedQs,
    );
  }

  void _mergeSyncedTests(List<MockTestSummary> incoming, {bool replaceRemote = false}) {
    if (incoming.isEmpty && !replaceRemote) return;
    final Map<String, MockTestSummary> byId = {};
    if (!replaceRemote) {
      for (final existing in _mockTests) {
        if (!existing.id.startsWith('mock-') &&
            !existing.id.startsWith('pyp-') &&
            !existing.id.startsWith('sprint-') &&
            existing.id != 'wb-gk-pack') {
          byId[existing.id] = existing;
        }
      }
    }
    for (final item in incoming) {
      final prev = byId[item.id];
      byId[item.id] = (prev != null && prev.questions.isNotEmpty && item.questions.isEmpty)
          ? item.copyWith(questions: prev.questions)
          : item;
    }
    final syncedList = byId.values.toList();
    final seenTitles = syncedList.map((t) => t.title.toLowerCase()).toSet();
    _mockTests = [
      ...syncedList,
      ...MockWbData.mockTests.where(
        (m) => !seenTitles.contains(m.title.toLowerCase()),
      ),
    ];
  }

  /// Fetches the next window of `full_mock` metadata rows (20 per page) for [slug]
  /// (`'all'` or an exam slug), so adding 60+ or 500+ mocks in Supabase scales cleanly.
  Future<void> loadMoreMocksFor(String slug, {bool reset = false}) async {
    if (!AppConfig.hasSupabase || _isLoadingMoreMocks) return;
    final client = Supabase.instance.client;
    if (!reset && _hasMoreMocksBySlug[slug] == false) return;

    _isLoadingMoreMocks = true;
    notifyListeners();
    try {
      final offset = reset ? 0 : (_fullMockOffsetBySlug[slug] ?? 0);
      final examId = slug == 'all' ? null : _examIdBySlug[slug];
      if (slug != 'all' && examId == null) return;

      final existingById = {
        for (final m in _mockTests) m.id: m.questions,
      };
      var query = client
          .from('mock_tests')
          .select()
          .eq('is_published', true)
          .eq('test_type', 'full_mock');
      if (examId != null) {
        query = query.eq('exam_id', examId);
      }
      final rows = await query
          .order('title_en')
          .range(offset, offset + _fullMockPageSize - 1);

      final parsed = rows
          .map((t) => _parseMockRow(t, existingById[t['id'].toString()] ?? const <ExamQuestion>[]))
          .toList();

      _fullMockOffsetBySlug[slug] = offset + rows.length;
      _hasMoreMocksBySlug[slug] = rows.length >= _fullMockPageSize;
      _mergeSyncedTests(parsed);
    } catch (_) {
      // Preserve offline/cached mocks silently
    } finally {
      _isLoadingMoreMocks = false;
      notifyListeners();
    }
  }

  /// Syncs live exams, initial mock test window, current affairs, alerts, and PDFs from Supabase.
  /// Mock questions load lazily per-test via [ensureTestQuestionsLoaded].
  Future<void> refreshLiveContent({bool forceReload = false}) async {
    if (!AppConfig.hasSupabase) return;
    final client = Supabase.instance.client;

    try {
      final existingById = {
        for (final m in _mockTests) m.id: m.questions,
      };
      final currentUser = client.auth.currentUser;

      // Run independent catalog, user attempts, CA, alerts, and PDF queries concurrently.
      final examsFuture = client
          .from('exams')
          .select()
          .eq('is_active', true)
          .order('sort_order')
          .catchError((_) => <Map<String, dynamic>>[]);

      final attemptsFuture = currentUser == null
          ? Future<List<Map<String, dynamic>>>.value(const [])
          : client
              .from('test_attempts')
              .select('mock_test_id, accuracy_percent')
              .eq('user_id', currentUser.id)
              .eq('status', 'submitted')
              .catchError((_) => <Map<String, dynamic>>[]);

      final nonFullFuture = client
          .from('mock_tests')
          .select()
          .eq('is_published', true)
          .neq('test_type', 'full_mock')
          .order('title_en')
          .limit(200)
          .catchError((_) => <Map<String, dynamic>>[]);

      final caFuture = client
          .from('current_affairs')
          .select()
          .eq('is_published', true)
          .order('published_date', ascending: false)
          .limit(7)
          .catchError((_) => <Map<String, dynamic>>[]);

      final alertFuture = client
          .from('wb_exam_alerts')
          .select()
          .eq('is_published', true)
          .order('created_at', ascending: false)
          .catchError((_) => <Map<String, dynamic>>[]);

      final pdfFuture = client
          .from('study_pdfs')
          .select()
          .eq('is_published', true)
          .order('created_at', ascending: false)
          .catchError((_) => <Map<String, dynamic>>[]);

      final results = await Future.wait<dynamic>([
        examsFuture,
        attemptsFuture,
        nonFullFuture,
        caFuture,
        alertFuture,
        pdfFuture,
      ]);

      final examRows = results[0] as List<dynamic>;
      final attemptRows = results[1] as List<dynamic>;
      final nonFullRows = results[2] as List<dynamic>;
      final caRows = results[3] as List<dynamic>;
      final alertRows = results[4] as List<dynamic>;
      final pdfRows = results[5] as List<dynamic>;

      _syncedTestsCount = attemptRows.length;
      double accSum = 0;
      int accCount = 0;
      for (final row in attemptRows) {
        final m = row as Map<String, dynamic>;
        final tid = m['mock_test_id']?.toString();
        if (tid != null && tid.isNotEmpty) {
          _completedTestIds.add(tid);
        }
        final acc = (m['accuracy_percent'] as num?)?.toDouble();
        if (acc != null) {
          accSum += acc;
          accCount++;
        }
      }
      if (accCount > 0) {
        _syncedAvgAccuracy = accSum / accCount;
      }

      if (examRows.isNotEmpty) {
        _examIdBySlug.clear();
        _slugByExamId.clear();
        final parsedExams = <WbExamPreset>[];
        for (final raw in examRows) {
          final row = raw as Map<String, dynamic>;
          final slug = row['slug'] as String;
          final examId = row['id'].toString();
          _examIdBySlug[slug] = examId;
          _slugByExamId[examId] = slug;
          final fallback = MockWbData.examPresets.firstWhere(
            (e) => e.slug == slug,
            orElse: () => MockWbData.examPresets.first,
          );
          parsedExams.add(
            WbExamPreset(
              slug: slug,
              titleEn: row['title_en'] as String? ?? fallback.titleEn,
              titleBn: row['title_bn'] as String? ?? fallback.titleBn,
              subtitle: fallback.subtitle,
              conductingBody: row['conducting_body'] as String? ?? 'WBPSC',
              totalQuestions: (row['total_questions'] as num?)?.toInt() ?? 100,
              totalMarks: (row['total_marks'] as num?)?.toInt() ?? fallback.totalMarks,
              durationMinutes: (row['duration_minutes'] as num?)?.toInt() ?? 90,
              positiveMarks: (row['positive_marks'] as num?)?.toDouble() ?? 1.0,
              negativeMarks: (row['negative_marks'] as num?)?.toDouble() ?? 0.25,
            ),
          );
        }
        _exams = parsedExams;

        if (forceReload) {
          _fullMockOffsetBySlug.clear();
          _hasMoreMocksBySlug.clear();
        }
      }

      if (nonFullRows.isNotEmpty) {
        final parsedNonFull = nonFullRows
            .map((t) => _parseMockRow(
                  t as Map<String, dynamic>,
                  existingById[t['id'].toString()] ?? const <ExamQuestion>[],
                ))
            .toList();
        _mergeSyncedTests(parsedNonFull, replaceRemote: forceReload);
      }

      if (caRows.isNotEmpty) {
        final seenDates = <String>{};
        final dedupedCa = <CurrentAffairCapsule>[];
        for (final raw in caRows) {
          final ca = raw as Map<String, dynamic>;
          final pDate = ca['published_date']?.toString() ?? ca['id'].toString();
          if (!seenDates.add(pDate)) continue;
          dedupedCa.add(
            CurrentAffairCapsule(
              id: ca['id'].toString(),
              dateLabel: '$pDate • ${ca['category']}',
              title: ca['title_en'] as String? ?? 'WB Daily Capsule',
              bulletsEn: List<String>.from(ca['bullets_en'] as List? ?? []),
              bulletsBn: List<String>.from(ca['bullets_bn'] as List? ?? []),
            ),
          );
        }
        if (dedupedCa.isNotEmpty) _currentAffairsFeed = dedupedCa;
      }

      if (alertRows.isNotEmpty) {
        final seenAlerts = <String>{};
        final parsedAlerts = <WbExamAlert>[];
        for (final raw in alertRows) {
          final a = raw as Map<String, dynamic>;
          final title = a['title'] as String? ?? '';
          final body = a['conducting_body'] as String? ?? 'WBPSC';
          final key = '${body.toLowerCase()}::${title.toLowerCase().trim()}';
          if (title.isEmpty || !seenAlerts.add(key)) continue;
          final slug = a['exam_slug'] as String? ?? 'wbcs-prelims';
          final fallback = MockWbData.alerts.firstWhere(
            (m) => m.examSlug == slug || m.title.toLowerCase() == title.toLowerCase(),
            orElse: () => MockWbData.alerts.first,
          );
          parsedAlerts.add(
            WbExamAlert(
              id: a['id'].toString(),
              body: body,
              examSlug: slug,
              title: title,
              titleBn: (a['title_bn'] as String?)?.trim().isNotEmpty == true
                  ? a['title_bn'] as String
                  : fallback.titleBn,
              statusBadge: a['status_badge'] as String? ?? 'Upcoming',
              summary: a['summary'] as String? ?? '',
              summaryBn: (a['summary_bn'] as String?)?.trim().isNotEmpty == true
                  ? a['summary_bn'] as String
                  : fallback.summaryBn,
              deadlineLabel: (a['last_date_label'] as String?)?.trim().isNotEmpty == true
                  ? a['last_date_label'] as String
                  : (a['deadline_date']?.toString() ?? 'Check Notice'),
              examDateLabel: (a['exam_date_label'] as String?)?.trim().isNotEmpty == true
                  ? a['exam_date_label'] as String
                  : (a['exam_date']?.toString() ?? 'TBA'),
              officialUrl: a['official_url'] as String? ?? 'https://psc.wb.gov.in',
              qualificationEn: (a['qualification_en'] as String?)?.trim().isNotEmpty == true
                  ? a['qualification_en'] as String
                  : fallback.qualificationEn,
              qualificationBn: (a['qualification_bn'] as String?)?.trim().isNotEmpty == true
                  ? a['qualification_bn'] as String
                  : fallback.qualificationBn,
              vacanciesLabel: (a['vacancies_label'] as String?)?.trim().isNotEmpty == true
                  ? a['vacancies_label'] as String
                  : fallback.vacanciesLabel,
              ageLimitLabel: (a['age_limit_label'] as String?)?.trim().isNotEmpty == true
                  ? a['age_limit_label'] as String
                  : fallback.ageLimitLabel,
              feeLabel: (a['fee_label'] as String?)?.trim().isNotEmpty == true
                  ? a['fee_label'] as String
                  : fallback.feeLabel,
              selectionEn: (a['selection_en'] as String?)?.trim().isNotEmpty == true
                  ? a['selection_en'] as String
                  : fallback.selectionEn,
              selectionBn: (a['selection_bn'] as String?)?.trim().isNotEmpty == true
                  ? a['selection_bn'] as String
                  : fallback.selectionBn,
            ),
          );
        }
        if (parsedAlerts.isNotEmpty) _alerts = parsedAlerts;
      }

      if (pdfRows.isNotEmpty) {
        _pdfNotes = pdfRows.map((raw) {
          final p = raw as Map<String, dynamic>;
          final id = p['id'].toString();
          return StudyPdfItem(
            id: id,
            title: p['title_en'] as String? ?? 'Study PDF',
            sizeLabel: p['file_size_label'] as String? ?? '1.5 MB',
            examTag: p['exam_slug'] as String? ?? 'WB Exams',
            isSavedOffline: _downloadedPdfIds.contains(id),
            fileUrl: p['file_url'] as String?,
          );
        }).toList();
      }

      notifyListeners();

      // Load active exam full mocks window & advance if already completed.
      if (examRows.isNotEmpty) {
        await loadMoreMocksFor(
          _selectedExamSlug,
          reset: forceReload || (_fullMockOffsetBySlug[_selectedExamSlug] ?? 0) == 0,
        );
        var safety = 0;
        while (safety < 15 && hasMoreMocksFor(_selectedExamSlug)) {
          final uncompleted = _mockTests
              .where((m) =>
                  m.examSlug == _selectedExamSlug &&
                  m.testType == 'full_mock' &&
                  !_completedTestIds.contains(m.id))
              .length;
          if (uncompleted >= 2) break;
          await loadMoreMocksFor(_selectedExamSlug);
          safety++;
        }
        if (_testsFilterSlug != _selectedExamSlug) {
          await loadMoreMocksFor(
            _testsFilterSlug,
            reset: forceReload || (_fullMockOffsetBySlug[_testsFilterSlug] ?? 0) == 0,
          );
        }
      }
    } catch (_) {
      // Preserve offline fallback silently
    }
  }

  Future<void> saveTestAttempt(TestAttemptResult result) async {
    _attemptHistory.insert(0, result);
    if (!result.test.id.startsWith(quickSprintPrefix) &&
        !result.test.id.startsWith(topicDrillPrefix)) {
      _completedTestIds.add(result.test.id);
    }
    for (var i = 0; i < result.test.questions.length; i++) {
      final q = result.test.questions[i];
      _questionCacheById[q.id] = q;
      final chosen = result.selectedAnswers[i];
      final isSkipped = chosen == null;
      final isCorrect = !isSkipped && chosen == q.correctIndex;
      final isWrong = !isSkipped && !isCorrect;
      if (!isSkipped) {
        if (isCorrect) {
          _wrongQuestionIds.remove(q.id);
        } else {
          _wrongQuestionIds.add(q.id);
        }
      }
      final key = '${q.sectionName}::${q.topic}';
      final prev = _topicStats[key] ??
          TopicPerfStat(topic: q.topic, sectionName: q.sectionName);
      _topicStats[key] = prev.merge(
        isCorrect: isCorrect,
        isWrong: isWrong,
        isSkipped: isSkipped,
        seconds: result.timeForQuestion(i),
      );
    }
    _dailyAnswered += result.selectedAnswers.length;
    _totalXp += (result.correctCount * 10) + 25;
    final dayIdx = (DateTime.now().weekday - 1).clamp(0, 6);
    _weeklyDailyCounts[dayIdx] += result.selectedAnswers.length;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('daily_answered', _dailyAnswered);
    await prefs.setInt('total_xp', _totalXp);
    await prefs.setStringList(
      'weekly_daily_counts',
      _weeklyDailyCounts.map((e) => e.toString()).toList(),
    );
    await prefs.setStringList('wrong_q_ids', _wrongQuestionIds.toList());
    await prefs.setStringList('completed_test_ids', _completedTestIds.toList());
    await prefs.setString(
      'topic_perf_stats',
      jsonEncode(_topicStats.map((k, v) => MapEntry(k, v.toJson()))),
    );
    notifyListeners();

    // Auto-prefetch next 20-mock window once user nears the end of currently loaded mocks for an exam
    final loadedFullCount = _mockTests
        .where((m) => m.examSlug == result.test.examSlug && m.testType == 'full_mock')
        .length;
    final completedFullCount = _mockTests
        .where((m) =>
            m.examSlug == result.test.examSlug &&
            m.testType == 'full_mock' &&
            _completedTestIds.contains(m.id))
        .length;
    if (loadedFullCount - completedFullCount <= 3 &&
        hasMoreMocksFor(result.test.examSlug)) {
      loadMoreMocksFor(result.test.examSlug);
    }

    if (!AppConfig.hasSupabase) return;
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      await Supabase.instance.client
          .from('profiles')
          .update({'total_xp': _totalXp, 'streak_days': _streakDays})
          .eq('id', user.id);
    } catch (_) {
      // Ignore profile sync errors offline
    }
    try {
      await Supabase.instance.client.from('test_attempts').insert({
        'user_id': user.id,
        'mock_test_id': result.test.id,
        'score': result.score,
        'correct_count': result.correctCount,
        'wrong_count': result.wrongCount,
        'skipped_count': result.skippedCount,
        'accuracy_percent': result.accuracyPercent,
        'time_spent_seconds': result.timeSpentSeconds,
        'status': 'submitted',
        'submitted_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (_) {
      // Ignore for offline mock IDs not yet in Supabase UUID format
    }
  }

  Future<void> enterAsGuest() async {
    _isGuest = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_guest', true);
    notifyListeners();
  }

  Future<void> _syncLocalProgressAfterLogin({
    String? fallbackName,
    bool refreshCatalog = true,
  }) async {
    if (!AppConfig.hasSupabase) return;
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_guest', false);

    Map<String, dynamic>? existing;
    try {
      existing = await Supabase.instance.client
          .from('profiles')
          .select(
            'full_name, district, target_exam_slug, preferred_lang, daily_goal_qs, streak_days, total_xp, onboarding_completed',
          )
          .eq('id', user.id)
          .maybeSingle();
    } catch (_) {}

    final remoteName = (existing?['full_name'] as String?)?.trim() ?? '';
    final remoteDistrict = (existing?['district'] as String?)?.trim() ?? '';
    final remoteExam =
        (existing?['target_exam_slug'] as String?)?.trim() ?? '';
    final remoteLang = (existing?['preferred_lang'] as String?)?.trim() ?? '';
    final remoteGoal = (existing?['daily_goal_qs'] as num?)?.toInt();
    final remoteXp = (existing?['total_xp'] as num?)?.toInt() ?? 0;
    final remoteStreak = (existing?['streak_days'] as num?)?.toInt() ?? 0;
    final remoteOnboarded = (existing?['onboarding_completed'] as bool?) ?? false;

    if (existing != null && remoteOnboarded) {
      _userName = remoteName;
      if (remoteDistrict.isNotEmpty) _userDistrict = remoteDistrict;
      if (remoteExam.isNotEmpty) _selectedExamSlug = remoteExam;
      if (remoteGoal != null && remoteGoal >= 5) _dailyGoal = remoteGoal;
      if (remoteXp > _totalXp) _totalXp = remoteXp;
      if (remoteStreak > _streakDays) _streakDays = remoteStreak;
      if (remoteLang == 'en') {
        _language = StudyLanguage.en;
      } else if (remoteLang == 'bn') {
        _language = StudyLanguage.bn;
      }
      _profileCompleted = true;
      await prefs.setBool('profile_completed', true);
      await prefs.setString('user_name', _userName);
      await prefs.setString('user_district', _userDistrict);
      await prefs.setString('target_exam', _selectedExamSlug);
      await prefs.setInt('daily_goal', _dailyGoal);
      await prefs.setInt('study_lang_v2', _language.index);
    } else {
      if (fallbackName != null && fallbackName.trim().isNotEmpty) {
        _userName = fallbackName.trim();
      } else if (_userName == 'WB Aspirant') {
        final metaName =
            (user.userMetadata?['full_name'] as String?) ??
            (user.userMetadata?['name'] as String?);
        if (metaName != null && metaName.trim().isNotEmpty) {
          _userName = metaName.trim();
        } else if (user.email != null && user.email!.contains('@')) {
          _userName = user.email!.split('@').first;
        }
      }
      await prefs.setString('user_name', _userName);
      try {
        await Supabase.instance.client.from('profiles').upsert({
          'id': user.id,
          'full_name': _userName,
          'district': _userDistrict,
          'target_exam_slug': _selectedExamSlug,
          'preferred_lang': _language == StudyLanguage.en ? 'en' : 'bn',
          'daily_goal_qs': _dailyGoal,
          'total_xp': _totalXp,
          'streak_days': _streakDays,
        });
      } catch (_) {}
    }

    notifyListeners();
    unawaited(_refreshAdminStatus());
    if (refreshCatalog) {
      await refreshLiveContent();
    }
  }

  Future<void> _refreshAdminStatus() async {
    if (!AppConfig.hasSupabase ||
        Supabase.instance.client.auth.currentUser == null) {
      _isAdmin = false;
      return;
    }
    try {
      final res = await Supabase.instance.client.rpc('is_admin');
      final next = res == true;
      if (next != _isAdmin) {
        _isAdmin = next;
        notifyListeners();
      }
    } catch (_) {
      _isAdmin = false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchQuestionReports({
    String status = 'open',
  }) async {
    if (!AppConfig.hasSupabase || !_isAdmin) return const [];
    try {
      final query = Supabase.instance.client
          .from('question_reports')
          .select();
      final rows = status == 'all'
          ? await query.order('created_at', ascending: false).limit(50)
          : await query
              .eq('status', status)
              .order('created_at', ascending: false)
              .limit(50);
      return List<Map<String, dynamic>>.from(rows as List);
    } catch (_) {
      return const [];
    }
  }

  Future<String?> resolveQuestionReport({
    required String reportId,
    required String status,
    String adminNote = '',
  }) async {
    if (!AppConfig.hasSupabase || !_isAdmin) return 'Admin sign-in required';
    try {
      await Supabase.instance.client.from('question_reports').update({
        'status': status,
        'admin_note': adminNote,
        'resolved_by': Supabase.instance.client.auth.currentUser?.id,
        'resolved_at': DateTime.now().toIso8601String(),
      }).eq('id', reportId);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> adminPublishQuestion(Map<String, dynamic> payload) async {
    if (!AppConfig.hasSupabase || !_isAdmin) return 'Admin sign-in required';
    try {
      await Supabase.instance.client.from('questions').insert(payload);
      _topicsCacheBySlug.remove(payload['exam_slug'] as String? ?? '');
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<({List<Map<String, dynamic>> questions, String? error})>
      adminGenerateMcqs({
    required String examSlug,
    required String sectionSlug,
    required String topic,
    String difficulty = 'mixed',
    String questionFormat = 'mcq',
    int count = 5,
  }) async {
    if (!AppConfig.hasSupabase || !_isAdmin) {
      return (
        questions: const <Map<String, dynamic>>[],
        error: 'Admin sign-in required',
      );
    }
    try {
      final res = await Supabase.instance.client.functions.invoke(
        'ai-generate-mcqs',
        body: {
          'examSlug': examSlug,
          'sectionSlug': sectionSlug,
          'topic': topic,
          'difficulty': difficulty,
          'questionFormat': questionFormat,
          'count': count,
        },
      );
      final data = res.data;
      if (data is Map && data['questions'] is List) {
        return (
          questions: List<Map<String, dynamic>>.from(
            (data['questions'] as List).whereType<Map>(),
          ),
          error: null,
        );
      }
      return (
        questions: const <Map<String, dynamic>>[],
        error: 'Empty generator response',
      );
    } catch (e) {
      return (questions: const <Map<String, dynamic>>[], error: e.toString());
    }
  }

  Future<String?> adminPublishJobAlert(Map<String, dynamic> payload) async {
    if (!AppConfig.hasSupabase || !_isAdmin) return 'Admin sign-in required';
    try {
      await Supabase.instance.client.from('wb_exam_alerts').insert(payload);
      await refreshLiveContent();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> adminUpdateQuestionById({
    required String questionId,
    required Map<String, dynamic> updates,
  }) async {
    if (!AppConfig.hasSupabase || !_isAdmin) return 'Admin sign-in required';
    try {
      await Supabase.instance.client
          .from('questions')
          .update(updates)
          .eq('id', questionId);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signInWithEmail(String email, String password) async {
    if (!AppConfig.hasSupabase) {
      await enterAsGuest();
      return null;
    }
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      _isGuest = false;
      await _syncLocalProgressAfterLogin();
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    if (!AppConfig.hasSupabase) {
      _userName = fullName.trim().isEmpty ? 'WB Aspirant' : fullName.trim();
      await enterAsGuest();
      return null;
    }
    try {
      final res = await Supabase.instance.client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName.trim()},
      );
      if (res.session == null) {
        return 'Account created! Please check your email inbox to confirm, then Sign In.';
      }
      _isGuest = false;
      await _syncLocalProgressAfterLogin(fallbackName: fullName);
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> sendPasswordReset(String email) async {
    if (!AppConfig.hasSupabase) {
      return 'Offline mode active — no password reset required.';
    }
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email.trim());
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signInWithGoogle() async {
    if (!AppConfig.hasSupabase) {
      await enterAsGuest();
      return null;
    }
    try {
      final launched = await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'com.bengaliexamsathi.app://login-callback',
        authScreenLaunchMode: LaunchMode.externalApplication,
      );
      if (!launched) {
        return 'Could not open Google Sign-In browser. Please check browser settings.';
      }
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    _isGuest = false;
    _isAdmin = false;
    _profileCompleted = false;
    _recentQuickQuestionIds.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_guest', false);
    await prefs.setBool('profile_completed', false);
    await prefs.remove('recent_quick_q_ids');
    if (AppConfig.hasSupabase) {
      await Supabase.instance.client.auth.signOut();
    }
    notifyListeners();
  }

  /// Permanently deletes the signed-in user's account & synced cloud data (Play Store requirement),
  /// or clears local Guest data when running offline/as Guest.
  Future<String?> deleteAccount() async {
    if (AppConfig.hasSupabase &&
        Supabase.instance.client.auth.currentUser != null) {
      try {
        await Supabase.instance.client.rpc('delete_my_account');
      } catch (e) {
        return e.toString();
      }
      try {
        await Supabase.instance.client.auth.signOut();
      } catch (_) {}
    }

    _isGuest = false;
    _isAdmin = false;
    _profileCompleted = false;
    _userName = 'WB Aspirant';
    _userDistrict = 'Kolkata';
    _selectedExamSlug = 'wbcs-prelims';
    _dailyGoal = 20;
    _dailyAnswered = 0;
    _streakDays = 0;
    _totalXp = 0;
    _weeklyDailyCounts = [0, 0, 0, 0, 0, 0, 0];
    _savedTestDrafts.clear();
    _bookmarkedQuestionIds.clear();
    _wrongQuestionIds.clear();
    _completedTestIds.clear();
    _topicStats.clear();
    _attemptHistory.clear();
    _recentQuickQuestionIds.clear();

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
    return null;
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    notifyListeners();
  }

  Future<void> setLanguage(StudyLanguage lang) async {
    final normalized =
        lang == StudyLanguage.en ? StudyLanguage.en : StudyLanguage.bn;
    _language = normalized;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('study_lang_v2', normalized.index);
    notifyListeners();
  }

  /// Exam-style 1-tap toggle between Bengali and English
  void toggleBnEn() {
    setLanguage(_language == StudyLanguage.en ? StudyLanguage.bn : StudyLanguage.en);
  }

  void cycleLanguage() {
    toggleBnEn();
  }

  Future<void> setSelectedExam(String slug, {bool alsoFilterTests = false}) async {
    _selectedExamSlug = slug;
    if (alsoFilterTests) {
      _testsFilterSlug = slug;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('target_exam', slug);
    notifyListeners();
    if (AppConfig.hasSupabase && (_fullMockOffsetBySlug[slug] ?? 0) == 0) {
      loadMoreMocksFor(slug, reset: true);
    }
  }

  void setTestsFilter(String slug) {
    _testsFilterSlug = slug;
    notifyListeners();
    if (AppConfig.hasSupabase && (_fullMockOffsetBySlug[slug] ?? 0) == 0) {
      loadMoreMocksFor(slug, reset: true);
    }
  }

  void setTestsTypeFilter(String type) {
    _testsTypeFilter = type;
    notifyListeners();
  }

  void setTestsDifficultyFilter(String diff) {
    _testsDifficultyFilter = diff;
    notifyListeners();
  }

  Future<void> toggleBookmark(String questionId) async {
    if (_bookmarkedQuestionIds.contains(questionId)) {
      _bookmarkedQuestionIds.remove(questionId);
    } else {
      _bookmarkedQuestionIds.add(questionId);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('bookmarked_q_ids', _bookmarkedQuestionIds.toList());
  }

  List<ExamQuestion> resolveQuestionsByIds(Set<String> ids) {
    final Map<String, ExamQuestion> pool = Map.of(_questionCacheById);
    for (final test in _mockTests) {
      for (final q in test.questions) {
        pool[q.id] = q;
      }
    }
    for (final q in [
      ...MockWbData.wbcsQuestions,
      ...MockWbData.wbpQuestions,
      ...MockWbData.foodSiQuestions,
      ...MockWbData.tetQuestions,
      ...MockWbData.clerkshipQuestions,
      ...MockWbData.anmGnmQuestions,
      ...MockWbData.wbSpecialQuestions,
      ...WbPyqBank.wbcsPyqQuestions,
      ...WbPyqBank.wbpPyqQuestions,
      ...WbPyqBank.foodSiPyqQuestions,
      ...WbPyqBank.clerkshipPyqQuestions,
      ...WbPyqBank.tetPyqQuestions,
      ...WbPyqBank.anmGnmPyqQuestions,
    ]) {
      pool.putIfAbsent(q.id, () => q);
    }
    return ids.map((id) => pool[id]).whereType<ExamQuestion>().toList();
  }

  void togglePdfOffline(String pdfId) {
    if (_downloadedPdfIds.contains(pdfId)) {
      _downloadedPdfIds.remove(pdfId);
    } else {
      _downloadedPdfIds.add(pdfId);
    }
    notifyListeners();
  }

  Future<void> cycleQuestionFontScale() async {
    if (_questionFontScale < 1.1) {
      _questionFontScale = 1.15;
    } else if (_questionFontScale < 1.22) {
      _questionFontScale = 1.28;
    } else {
      _questionFontScale = 1.0;
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('q_font_scale', _questionFontScale);
  }

  Future<void> saveTestDraft({
    required String testId,
    required int currentIndex,
    required int remainingSeconds,
    required Map<int, int> selectedAnswers,
    required Set<int> markedForReview,
    required Map<int, int> questionTimeSeconds,
  }) async {
    _savedTestDrafts[testId] = {
      'currentIndex': currentIndex,
      'remainingSeconds': remainingSeconds,
      'selectedAnswers': selectedAnswers.map((k, v) => MapEntry('$k', v)),
      'markedForReview': markedForReview.toList(),
      'questionTimeSeconds': questionTimeSeconds.map((k, v) => MapEntry('$k', v)),
    };
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('active_test_drafts', jsonEncode(_savedTestDrafts));
  }

  Future<void> clearTestDraft(String testId) async {
    if (_savedTestDrafts.remove(testId) != null) {
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('active_test_drafts', jsonEncode(_savedTestDrafts));
    }
  }

  Future<String> reportQuestionIssue({
    required ExamQuestion question,
    required String reason,
  }) async {
    if (AppConfig.hasSupabase) {
      try {
        await Supabase.instance.client.from('question_reports').insert({
          'question_id': question.id,
          if (Supabase.instance.client.auth.currentUser != null)
            'user_id': Supabase.instance.client.auth.currentUser!.id,
          'exam_slug': question.examSlug,
          'section_name': question.sectionName,
          'topic': question.topic,
          'reason': reason,
          'question_snapshot':
              question.questionEn.isNotEmpty ? question.questionEn : question.questionBn,
        });
      } catch (_) {}
    }
    return tr(
      'ধন্যবাদ! প্রশ্নটি রিভিউয়ের জন্য পাঠানো হয়েছে।',
      'Reported! Our team will review and fix this question.',
    );
  }

  Future<void> recordAnsweredQuestions(int count) async {
    _dailyAnswered += count;
    _totalXp += count * 5;
    final dayIdx = (DateTime.now().weekday - 1).clamp(0, 6);
    _weeklyDailyCounts[dayIdx] += count;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('daily_answered', _dailyAnswered);
    await prefs.setInt('total_xp', _totalXp);
    await prefs.setStringList(
      'weekly_daily_counts',
      _weeklyDailyCounts.map((e) => e.toString()).toList(),
    );
    notifyListeners();
  }

  Future<void> updateUserProfile({
    String? name,
    String? district,
    String? targetExamSlug,
    int? dailyGoal,
    StudyLanguage? language,
    bool markCompleted = true,
  }) async {
    if (name != null && name.trim().isNotEmpty) {
      _userName = name.trim();
    }
    if (district != null && district.trim().isNotEmpty) {
      _userDistrict = district.trim();
    }
    if (targetExamSlug != null) {
      _selectedExamSlug = targetExamSlug;
    }
    if (dailyGoal != null && dailyGoal >= 5) {
      _dailyGoal = dailyGoal;
    }
    if (language != null) {
      _language = language;
    }
    if (markCompleted) {
      _profileCompleted = true;
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', _userName);
    await prefs.setString('user_district', _userDistrict);
    await prefs.setString('target_exam', _selectedExamSlug);
    await prefs.setInt('daily_goal', _dailyGoal);
    await prefs.setInt('study_lang_v2', _language.index);
    if (markCompleted) {
      await prefs.setBool('profile_completed', true);
    }

    if (AppConfig.hasSupabase) {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        try {
          await Supabase.instance.client.from('profiles').upsert({
            'id': user.id,
            'full_name': _userName,
            'district': _userDistrict,
            'target_exam_slug': _selectedExamSlug,
            'preferred_lang': _language == StudyLanguage.en ? 'en' : 'bn',
            'daily_goal_qs': _dailyGoal,
            'total_xp': _totalXp,
            'streak_days': _streakDays,
            if (markCompleted) 'onboarding_completed': true,
          });
        } catch (_) {
          // Keep local updates even if schema migration 004 hasn't run yet
        }
      }
    }
  }

  Future<List<LeaderboardEntry>> fetchLeaderboard({String examSlug = 'all'}) async {
    final List<LeaderboardEntry> entries = [];
    final currentUserId = AppConfig.hasSupabase
        ? Supabase.instance.client.auth.currentUser?.id
        : null;

    if (AppConfig.hasSupabase) {
      try {
        final rows = await Supabase.instance.client.rpc(
          'get_weekly_leaderboard',
          params: {'p_exam_slug': examSlug == 'all' ? null : examSlug},
        );
        if (rows is List) {
          for (final r in rows) {
            final row = r as Map<String, dynamic>;
            final uid = row['user_id']?.toString();
            final isSelf = currentUserId != null && uid == currentUserId;
            final remoteXp = (row['total_xp'] as num?)?.toInt() ?? 0;
            final remoteTests = (row['tests_taken'] as num?)?.toInt() ?? 0;
            entries.add(
              LeaderboardEntry(
                rank: 0,
                name: row['display_name'] as String? ?? 'WB Aspirant',
                district: row['district'] as String? ?? 'Kolkata',
                examSlug: row['target_exam_slug'] as String? ?? 'wbcs-prelims',
                totalXp: isSelf && _totalXp > remoteXp ? _totalXp : remoteXp,
                streakDays: (row['streak_days'] as num?)?.toInt() ?? 0,
                accuracyPercent: (row['avg_accuracy'] as num?)?.toDouble() ?? 0,
                testsTaken: isSelf && totalMocksCompleted > remoteTests
                    ? totalMocksCompleted
                    : remoteTests,
                isCurrentUser: isSelf,
              ),
            );
          }
        }
      } catch (_) {
        // Fallback to curated WB benchmark leaderboard if RPC not yet deployed
      }
    }

    if (entries.isEmpty) {
      const seed = [
        LeaderboardEntry(
          rank: 1,
          name: 'Anirban Chatterjee',
          district: 'Howrah',
          examSlug: 'wbcs-prelims',
          totalXp: 1420,
          streakDays: 24,
          accuracyPercent: 89.5,
          testsTaken: 14,
        ),
        LeaderboardEntry(
          rank: 2,
          name: 'Subhamita Das',
          district: 'Nadia',
          examSlug: 'anm-gnm',
          totalXp: 1290,
          streakDays: 19,
          accuracyPercent: 86.0,
          testsTaken: 12,
        ),
        LeaderboardEntry(
          rank: 3,
          name: 'Souvik Mondal',
          district: 'Murshidabad',
          examSlug: 'wbp-constable',
          totalXp: 1140,
          streakDays: 16,
          accuracyPercent: 83.2,
          testsTaken: 11,
        ),
        LeaderboardEntry(
          rank: 4,
          name: 'Pritam Mahato',
          district: 'Purulia',
          examSlug: 'wbpsc-food-si',
          totalXp: 960,
          streakDays: 14,
          accuracyPercent: 79.4,
          testsTaken: 9,
        ),
        LeaderboardEntry(
          rank: 5,
          name: 'Riya Roy',
          district: 'Darjeeling',
          examSlug: 'wb-primary-tet',
          totalXp: 820,
          streakDays: 11,
          accuracyPercent: 77.0,
          testsTaken: 8,
        ),
        LeaderboardEntry(
          rank: 6,
          name: 'Argha Sen',
          district: 'Paschim Bardhaman',
          examSlug: 'wbpsc-clerkship',
          totalXp: 650,
          streakDays: 9,
          accuracyPercent: 74.5,
          testsTaken: 6,
        ),
      ];
      entries.addAll(
        seed.where((e) => examSlug == 'all' || e.examSlug == examSlug),
      );
    }

    if (!entries.any((e) => e.isCurrentUser) &&
        (examSlug == 'all' || examSlug == _selectedExamSlug)) {
      entries.add(
        LeaderboardEntry(
          rank: 0,
          name: '$_userName (You)',
          district: _userDistrict,
          examSlug: _selectedExamSlug,
          totalXp: _totalXp,
          streakDays: _streakDays,
          accuracyPercent: weeklyAccuracyPercent,
          testsTaken: _attemptHistory.length,
          isCurrentUser: true,
        ),
      );
    }

    entries.sort((a, b) => b.totalXp.compareTo(a.totalXp));
    return List.generate(
      entries.length,
      (i) => entries[i].copyWith(rank: i + 1),
    );
  }

  /// Calls the Supabase `ai-tutor` Edge Function (Gemini API stays server-side).
  Future<String> askAiSathi({
    required String prompt,
    String mode = 'doubt',
    String? imageBase64,
    String? imageMimeType,
  }) async {
    if (AppConfig.hasSupabase) {
      try {
        final res = await Supabase.instance.client.functions.invoke(
          'ai-tutor',
          body: {
            'prompt': prompt,
            'mode': mode,
            'language': _language == StudyLanguage.en ? 'en' : 'bn',
            'telemetry': buildCoachTelemetryPayload(),
            if (imageBase64 != null) 'imageBase64': imageBase64,
            if (imageMimeType != null) 'imageMimeType': imageMimeType,
          },
        );
        final data = res.data as Map<String, dynamic>?;
        if (data != null && data['reply'] != null) {
          return data['reply'] as String;
        }
      } catch (e) {
        final msg = e.toString();
        if (msg.contains('404') || msg.contains('NOT_FOUND')) {
          return '${_offlineAiReply(prompt, mode)}\n\n(Note: Live Cloud Study Mentor সেবাটি এখনো যুক্ত হয়নি। Offline guide দেখানো হচ্ছে।)';
        }
        return 'Sathi Mentor connection issue: $e';
      }
    }

    return _offlineAiReply(prompt, mode);
  }

  String _offlineAiReply(String prompt, String mode) {
    if (mode == 'study_plan') {
      final weakList = weakestTopics;
      final slowList = slowestTopics;
      final weakTxt = weakList.isNotEmpty
          ? '${weakList.first.topic} (${weakList.first.accuracyPercent.toStringAsFixed(0)}% Acc)'
          : 'Arithmetic & WB Geography';
      final slowTxt = slowList.isNotEmpty
          ? '${slowList.first.topic} (${slowList.first.avgSecondsPerQ.toStringAsFixed(0)}s/Q)'
          : 'Time & Work / Data Sets';
      final traps = impulsiveTrapTopics.isNotEmpty
          ? '${impulsiveTrapTopics.first.fastWrongCount} fast mistakes (<20s)'
          : 'Negative marking control';
      return '${activePreset.titleEn} Personalized Study Plan (Offline Coach):\n'
          '• Accuracy: ${weeklyAccuracyPercent.toStringAsFixed(0)}% | Daily Goal: $_dailyAnswered/$_dailyGoal Qs\n'
          '• Weakest Topic: $weakTxt\n'
          '• Slowest Topic: $slowTxt\n'
          '• Speed vs Accuracy Tip: $traps — 50-50 doubtful MCQ-তে তাড়াহুড়ো করবেন না।\n'
          '• 7-Day Action:\n'
          '  1. প্রতিদিন সকালে ১৫ মিনিট $weakTxt রিভিশন ও Wrong Bank প্র্যাকটিস।\n'
          '  2. Study Hub -> Math Shortcuts দিয়ে $slowTxt-এর শর্টকাট সূত্র অভ্যাস করুন।\n'
          '  3. রাতে 1টি PYQ সেট + Daily CA Speed Quiz দিন।';
    }
    if (mode == 'mains_eval') {
      return 'WBCS / Clerkship Mains Evaluation (Preview):\n'
          '• Structure: 7.5/10 — Clear opening & factual body.\n'
          '• বাংলা ও ইংরেজি শব্দচয়ন আরও আনুষ্ঠানিক (formal) রাখুন।\n'
          '• Model Answer ও Format Checklist দেখতে Descriptive Exam Guide দেখুন।';
    }
    return 'Sathi Mentor (Offline Study Guide):\n'
        'প্রশ্ন: "$prompt"\n\n'
        '• Exam Shortcut: প্রথমে প্রশ্নটি কোন WBCS / WBP / Food SI / ANM-GNM টপিকের তা চিহ্নিত করুন এবং অঙ্কের ক্ষেত্রে unit ratio বা 18/5 rule ব্যবহার করুন।\n'
        '• বিস্তারিত শর্টকাট সূত্র পেতে Study Hub ট্যাবের Math Shortcuts & WB GK গাইড দেখুন।';
  }
}
