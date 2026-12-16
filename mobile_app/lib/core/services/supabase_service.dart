import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import '../../data/models/exam_models.dart';
import '../../data/mock_wb_data.dart';

/// Central application state & Supabase connector.
/// Falls back seamlessly to local/offline WB exam data if Supabase keys are not yet configured.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  bool _initialized = false;
  bool _isGuest = false;
  bool _darkMode = false;
  StudyLanguage _language = StudyLanguage.both;
  String _selectedExamSlug = 'wbcs-prelims';
  String _testsFilterSlug = 'all';
  int _streakDays = 12;
  int _dailyAnswered = 12;
  final int _dailyGoal = 20;
  final Set<String> _bookmarkedQuestionIds = {};
  final Set<String> _downloadedPdfIds = {'pdf-1', 'pdf-3'};

  bool get initialized => _initialized;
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
  Set<String> get downloadedPdfIds => _downloadedPdfIds;

  WbExamPreset get activePreset => MockWbData.examPresets.firstWhere(
        (e) => e.slug == _selectedExamSlug,
        orElse: () => MockWbData.examPresets.first,
      );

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
    final langIdx = prefs.getInt('study_lang') ?? StudyLanguage.both.index;
    _language = StudyLanguage.values[langIdx.clamp(0, 2)];
    _streakDays = prefs.getInt('streak_days') ?? 12;
    _dailyAnswered = prefs.getInt('daily_answered') ?? 12;
    _initialized = true;
    notifyListeners();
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
    await prefs.setInt('study_lang', lang.index);
    notifyListeners();
  }

  void cycleLanguage() {
    final next = StudyLanguage
        .values[(_language.index + 1) % StudyLanguage.values.length];
    setLanguage(next);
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

  void toggleBookmark(String questionId) {
    if (_bookmarkedQuestionIds.contains(questionId)) {
      _bookmarkedQuestionIds.remove(questionId);
    } else {
      _bookmarkedQuestionIds.add(questionId);
    }
    notifyListeners();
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
  /// When Supabase is not yet connected, returns a structured bilingual offline explanation.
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
        return 'AI Sathi server error: $e';
      }
    }

    return _offlineAiReply(prompt, mode);
  }

  String _offlineAiReply(String prompt, String mode) {
    if (mode == 'mains_eval') {
      return 'WBCS / Clerkship Mains Evaluation (Preview):\n'
          '• Structure: 7.5/10 — Clear opening & factual body.\n'
          '• বাংলা ও ইংরেজি শব্দচয়ন আরও আনুষ্ঠানিক (formal) রাখুন।\n'
          '• Connect Supabase + GEMINI_API_KEY for live full-essay AI grading.';
    }
    return 'AI Sathi (Offline Preview Mode):\n'
        'প্রশ্ন: "$prompt"\n\n'
        '• Exam Shortcut: প্রথমে প্রশ্নটি কোন WBCS / WBP / Food SI টপিকের তা চিহ্নিত করুন এবং অঙ্কের ক্ষেত্রে unit ratio বা 18/5 rule ব্যবহার করুন।\n'
        '• Live Gemini AI যুক্ত করতে Supabase Edge Function (`ai-tutor`) কনফিগার করুন।';
  }
}
