import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import '../../data/models/exam_models.dart';
import '../../data/mock_wb_data.dart';

/// Central application state & Supabase live sync connector.
/// Uses live Supabase data when tables are available, falling back seamlessly to offline MockWbData.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  bool _initialized = false;
  bool _checkedUpdateThisSession = false;
  bool _isGuest = false;
  bool _darkMode = false;
  StudyLanguage _language = StudyLanguage.bn;
  String _selectedExamSlug = 'wbcs-prelims';
  String _testsFilterSlug = 'all';
  int _streakDays = 12;
  int _dailyAnswered = 12;
  final int _dailyGoal = 20;
  final Set<String> _bookmarkedQuestionIds = {};
  final Set<String> _wrongQuestionIds = {};
  final List<TestAttemptResult> _attemptHistory = [];
  final Set<String> _downloadedPdfIds = {'pdf-1', 'pdf-3'};

  List<WbExamPreset> _exams = MockWbData.examPresets;
  List<MockTestSummary> _mockTests = MockWbData.mockTests;
  CurrentAffairCapsule _todayCapsule = MockWbData.todayCapsule;
  List<WbExamAlert> _alerts = MockWbData.alerts;
  List<StudyPdfItem> _pdfNotes = MockWbData.pdfNotes;

  bool get initialized => _initialized;
  bool get checkedUpdateThisSession => _checkedUpdateThisSession;
  bool get isGuest => _isGuest;
  bool get isLoggedIn =>
      _isGuest ||
      (AppConfig.hasSupabase &&
          Supabase.instance.client.auth.currentUser != null);
  bool get darkMode => _darkMode;
  StudyLanguage get language => _language;
  String get selectedExamSlug => _selectedExamSlug;
  String get testsFilterSlug => _testsFilterSlug;
  int get streakDays => _streakDays;
  int get dailyAnswered => _dailyAnswered;
  int get dailyGoal => _dailyGoal;
  Set<String> get bookmarkedQuestionIds => _bookmarkedQuestionIds;
  Set<String> get wrongQuestionIds => _wrongQuestionIds;
  List<TestAttemptResult> get attemptHistory => List.unmodifiable(_attemptHistory);
  Set<String> get downloadedPdfIds => _downloadedPdfIds;

  List<WbExamPreset> get exams => _exams;
  List<MockTestSummary> get mockTests => _mockTests;
  CurrentAffairCapsule get todayCapsule => _todayCapsule;
  List<WbExamAlert> get alerts => _alerts;
  List<StudyPdfItem> get pdfNotes => _pdfNotes;

  WbExamPreset get activePreset => _exams.firstWhere(
        (e) => e.slug == _selectedExamSlug,
        orElse: () => _exams.first,
      );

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
    final langIdx = prefs.getInt('study_lang_v2') ?? StudyLanguage.bn.index;
    _language = StudyLanguage.values[langIdx.clamp(0, 2)];
    _streakDays = prefs.getInt('streak_days') ?? 12;
    _dailyAnswered = prefs.getInt('daily_answered') ?? 12;
    _bookmarkedQuestionIds.addAll(prefs.getStringList('bookmarked_q_ids') ?? []);
    _wrongQuestionIds.addAll(prefs.getStringList('wrong_q_ids') ?? []);
    _initialized = true;
    notifyListeners();

    if (AppConfig.hasSupabase) {
      await refreshLiveContent();
    }
  }

  /// Syncs live exams, mock tests, questions, current affairs, alerts, and PDFs from Supabase.
  /// Silently preserves offline fallback data if tables are not yet created or network is offline.
  Future<void> refreshLiveContent() async {
    if (!AppConfig.hasSupabase) return;
    final client = Supabase.instance.client;

    try {
      final examRows = await client
          .from('exams')
          .select()
          .eq('is_active', true)
          .order('sort_order');

      if (examRows.isNotEmpty) {
        final Map<String, String> examIdToSlug = {};
        final parsedExams = <WbExamPreset>[];
        for (final row in examRows) {
          final slug = row['slug'] as String;
          examIdToSlug[row['id'] as String] = slug;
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
              durationMinutes: (row['duration_minutes'] as num?)?.toInt() ?? 90,
              positiveMarks: (row['positive_marks'] as num?)?.toDouble() ?? 1.0,
              negativeMarks: (row['negative_marks'] as num?)?.toDouble() ?? 0.25,
            ),
          );
        }
        _exams = parsedExams;

        final testRows = await client
            .from('mock_tests')
            .select()
            .eq('is_published', true)
            .order('created_at', ascending: false);

        final questionRows = await client
            .from('questions')
            .select()
            .eq('status', 'published');

        final parsedQuestions = questionRows.map((q) {
          final optsBn = List<String>.from(q['options_bn'] as List? ?? []);
          final optsEn = List<String>.from(q['options_en'] as List? ?? []);
          return ExamQuestion(
            id: q['id'].toString(),
            examSlug: q['exam_slug'] as String? ?? 'wbcs-prelims',
            sectionName: q['section_slug'] as String? ?? 'General',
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
        }).toList();

        if (testRows.isNotEmpty) {
          final syncedTests = <MockTestSummary>[];
          for (final t in testRows) {
            final slug = examIdToSlug[t['exam_id']] ?? 'wbcs-prelims';
            final matchingQs = parsedQuestions.where((q) => q.examSlug == slug).toList();
            if (matchingQs.isEmpty) continue;
            syncedTests.add(
              MockTestSummary(
                id: t['id'].toString(),
                examSlug: slug,
                badge: slug.toUpperCase(),
                title: t['title_en'] as String? ?? 'WB Mock Test',
                testType: t['test_type'] as String? ?? 'full_mock',
                totalQuestions: (t['total_questions'] as num?)?.toInt() ?? 100,
                durationMinutes: (t['duration_minutes'] as num?)?.toInt() ?? 90,
                positiveMarks: (t['positive_marks'] as num?)?.toDouble() ?? 1.0,
                negativeMarks: (t['negative_marks'] as num?)?.toDouble() ?? 0.25,
                estimatedCutoff: (t['estimated_cutoff'] as num?)?.toDouble() ?? 60.0,
                questions: matchingQs,
              ),
            );
          }
          if (syncedTests.isNotEmpty) {
            _mockTests = syncedTests;
          }
        }
      }

      final caRows = await client
          .from('current_affairs')
          .select()
          .eq('is_published', true)
          .order('published_date', ascending: false)
          .limit(1);
      if (caRows.isNotEmpty) {
        final ca = caRows.first;
        _todayCapsule = CurrentAffairCapsule(
          id: ca['id'].toString(),
          dateLabel: '${ca['published_date']} • ${ca['category']}',
          title: ca['title_en'] as String? ?? 'WB Daily Capsule',
          bulletsEn: List<String>.from(ca['bullets_en'] as List? ?? []),
          bulletsBn: List<String>.from(ca['bullets_bn'] as List? ?? []),
        );
      }

      final alertRows = await client
          .from('wb_exam_alerts')
          .select()
          .eq('is_published', true)
          .order('created_at', ascending: false);
      if (alertRows.isNotEmpty) {
        _alerts = alertRows.map((a) {
          return WbExamAlert(
            id: a['id'].toString(),
            body: a['conducting_body'] as String? ?? 'WBPSC',
            title: a['title'] as String? ?? '',
            statusBadge: a['status_badge'] as String? ?? 'Upcoming',
            summary: a['summary'] as String? ?? '',
            deadlineLabel: a['deadline_date']?.toString() ?? 'Check Notice',
            examDateLabel: a['exam_date']?.toString() ?? 'TBA',
            officialUrl: a['official_url'] as String? ?? 'https://psc.wb.gov.in',
          );
        }).toList();
      }

      final pdfRows = await client
          .from('study_pdfs')
          .select()
          .eq('is_published', true)
          .order('created_at', ascending: false);
      if (pdfRows.isNotEmpty) {
        _pdfNotes = pdfRows.map((p) {
          final id = p['id'].toString();
          return StudyPdfItem(
            id: id,
            title: p['title_en'] as String? ?? 'Study PDF',
            sizeLabel: p['file_size_label'] as String? ?? '1.5 MB',
            examTag: p['exam_slug'] as String? ?? 'WB Exams',
            isSavedOffline: _downloadedPdfIds.contains(id),
          );
        }).toList();
      }

      notifyListeners();
    } catch (_) {
      // Preserve offline fallback silently
    }
  }

  Future<void> saveTestAttempt(TestAttemptResult result) async {
    _attemptHistory.insert(0, result);
    result.selectedAnswers.forEach((idx, chosen) {
      if (idx < result.test.questions.length) {
        final q = result.test.questions[idx];
        if (q.correctIndex == chosen) {
          _wrongQuestionIds.remove(q.id);
        } else {
          _wrongQuestionIds.add(q.id);
        }
      }
    });
    _dailyAnswered += result.selectedAnswers.length;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('daily_answered', _dailyAnswered);
    await prefs.setStringList('wrong_q_ids', _wrongQuestionIds.toList());
    notifyListeners();

    if (!AppConfig.hasSupabase) return;
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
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

  Future<String?> sendPhoneOtp(String tenDigitPhone) async {
    if (!AppConfig.hasSupabase) {
      await enterAsGuest();
      return null;
    }
    try {
      await Supabase.instance.client.auth.signInWithOtp(
        phone: '+91$tenDigitPhone',
      );
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> verifyPhoneOtp(String tenDigitPhone, String otp) async {
    if (!AppConfig.hasSupabase) {
      await enterAsGuest();
      return null;
    }
    try {
      await Supabase.instance.client.auth.verifyOTP(
        phone: '+91$tenDigitPhone',
        token: otp,
        type: OtpType.sms,
      );
      _isGuest = false;
      notifyListeners();
      return null;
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
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'com.bengaliexamsathi.app://login-callback',
      );
      _isGuest = false;
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    _isGuest = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_guest', false);
    if (AppConfig.hasSupabase) {
      await Supabase.instance.client.auth.signOut();
    }
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    notifyListeners();
  }

  Future<void> setLanguage(StudyLanguage lang) async {
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('study_lang_v2', lang.index);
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
  }

  void setTestsFilter(String slug) {
    _testsFilterSlug = slug;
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
    final Map<String, ExamQuestion> pool = {};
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
      ...MockWbData.wbSpecialGkQuestions,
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

  Future<void> recordAnsweredQuestions(int count) async {
    _dailyAnswered += count;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('daily_answered', _dailyAnswered);
    notifyListeners();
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
    if (mode == 'mains_eval') {
      return 'WBCS / Clerkship Mains Evaluation (Preview):\n'
          '• Structure: 7.5/10 — Clear opening & factual body.\n'
          '• বাংলা ও ইংরেজি শব্দচয়ন আরও আনুষ্ঠানিক (formal) রাখুন।\n'
          '• Model Answer ও Format Checklist দেখতে Descriptive Exam Guide দেখুন।';
    }
    return 'Sathi Mentor (Offline Study Guide):\n'
        'প্রশ্ন: "$prompt"\n\n'
        '• Exam Shortcut: প্রথমে প্রশ্নটি কোন WBCS / WBP / Food SI / ANM-GNM টপিকের তা চিহ্নিত করুন এবং অঙ্কের ক্ষেত্রে unit ratio বা 18/5 rule ব্যবহার করুন।\n'
        '• বিস্তারিত শর্টকাট সূত্র পেতে Vault ট্যাবের Math Formula & GK Pattern গাইড দেখুন।';
  }
}
