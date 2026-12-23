import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bengali_exam_sathi/core/services/focus_reminder_service.dart';
import 'package:bengali_exam_sathi/core/services/ota_update_service.dart';
import 'package:bengali_exam_sathi/core/services/supabase_service.dart';
import 'package:bengali_exam_sathi/core/theme/theme.dart';
import 'package:bengali_exam_sathi/data/mock_wb_data.dart';
import 'package:bengali_exam_sathi/data/models/exam_models.dart';
import 'package:bengali_exam_sathi/data/wb_pyq_bank.dart';
import 'package:bengali_exam_sathi/features/admin/in_app_admin_screen.dart';
import 'package:bengali_exam_sathi/features/ai_sathi/ai_sathi_screen.dart';
import 'package:bengali_exam_sathi/features/alerts/settings_screen.dart';
import 'package:bengali_exam_sathi/features/auth/login_screen.dart';
import 'package:bengali_exam_sathi/features/auth/profile_setup_screen.dart';
import 'package:bengali_exam_sathi/features/home/home_screen.dart';
import 'package:bengali_exam_sathi/features/tests/live_test_screen.dart';
import 'package:bengali_exam_sathi/features/tests/tests_hub_screen.dart';
import 'package:bengali_exam_sathi/features/tests/topic_drills_screen.dart';
import 'package:bengali_exam_sathi/features/vault/pattern_notes_screen.dart';
import 'package:bengali_exam_sathi/features/vault/study_vault_screen.dart';

void main() {
  test('WBCS negative marking calculation is exact (+1.0 / -0.33)', () {
    final testSummary = MockWbData.mockTests.first;
    final result = TestAttemptResult(
      test: testSummary,
      selectedAnswers: {
        0: testSummary.questions[0].correctIndex,
        1: testSummary.questions[1].correctIndex,
        2: (testSummary.questions[2].correctIndex + 1) % 4,
      },
      markedForReview: const {},
      timeSpentSeconds: 180,
    );

    expect(result.correctCount, 2);
    expect(result.wrongCount, 1);
    expect(result.score, closeTo(1.67, 0.01));
    expect(result.accuracyPercent, closeTo(66.67, 0.1));
  });

  test('All 7 WB exam presets have dedicated organized mock tests and questions', () {
    expect(MockWbData.examPresets.length, 7);
    expect(MockWbData.examPresets.any((e) => e.slug == 'anm-gnm'), isTrue);
    for (final preset in MockWbData.examPresets) {
      final tests = MockWbData.mockTests.where((t) => t.examSlug == preset.slug);
      expect(tests, isNotEmpty, reason: 'Missing mock test for ${preset.slug}');
      expect(tests.first.questions, isNotEmpty);
      expect(tests.first.questions.first.examSlug, preset.slug);
    }
  });

  test('Descriptive prompts, Math shortcut chapters, and Static GK topics are populated', () {
    expect(MockWbData.descriptivePrompts.length, greaterThanOrEqualTo(3));
    expect(MockWbData.mathChapters.length, greaterThanOrEqualTo(5));
    expect(MockWbData.staticGkTopics.length, greaterThanOrEqualTo(4));
  });

  test('LeaderboardEntry copyWith preserves fields and updates rank', () {
    const entry = LeaderboardEntry(
      rank: 5,
      name: 'Test Aspirant',
      district: 'Bankura',
      examSlug: 'wbcs-prelims',
      totalXp: 850,
      streakDays: 10,
      accuracyPercent: 81.5,
      testsTaken: 7,
      isCurrentUser: true,
    );
    final updated = entry.copyWith(rank: 2);
    expect(updated.rank, 2);
    expect(updated.district, 'Bankura');
    expect(updated.isCurrentUser, isTrue);
  });

  test('Per-question time analytics tracks slowest question accurately', () {
    final testSummary = MockWbData.mockTests.first;
    final result = TestAttemptResult(
      test: testSummary,
      selectedAnswers: const {0: 0, 1: 1},
      markedForReview: const {},
      timeSpentSeconds: 95,
      questionTimeSeconds: const {0: 18, 1: 52, 2: 25},
    );
    expect(result.timeForQuestion(1), 52);
    expect(result.slowestQuestionIndex, 1);
  });

  test('All 6 core WB exams have dedicated Previous Year Papers (pyp) in MockWbData', () {
    final coreSlugs = [
      'wbcs-prelims',
      'wbp-constable',
      'wbpsc-food-si',
      'wb-primary-tet',
      'wbpsc-clerkship',
      'anm-gnm',
    ];
    for (final slug in coreSlugs) {
      final pypTests = MockWbData.mockTests
          .where((t) => t.examSlug == slug && t.testType == 'pyp');
      expect(pypTests, isNotEmpty, reason: 'Missing PYP test for $slug');
      expect(pypTests.first.questions.length, greaterThanOrEqualTo(6));
    }
    expect(WbPyqBank.wbcsPyqQuestions.length, greaterThanOrEqualTo(10));
    expect(WbPyqBank.foodSiPyqQuestions.length, greaterThanOrEqualTo(8));
  });

  test('Sequential unlocking locks Mock 02 until Mock 01 completes, keeping PYQ open', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState.instance;
    final mock01 = MockWbData.mockTests.firstWhere((t) => t.id == 'mock-wbcs-01');
    final mock02 = MockWbData.mockTests.firstWhere((t) => t.id == 'mock-wbcs-02');
    final pyp = MockWbData.mockTests.firstWhere((t) => t.id == 'pyp-wbcs-2023');

    expect(state.isTestLocked(mock01), isFalse);
    expect(state.isTestLocked(mock02), isTrue);
    expect(state.prerequisiteMockFor(mock02)?.id, mock01.id);
    expect(state.isTestLocked(pyp), isFalse);

    await state.saveTestAttempt(
      TestAttemptResult(
        test: mock01,
        selectedAnswers: {0: mock01.questions[0].correctIndex},
        markedForReview: const {},
        timeSpentSeconds: 60,
      ),
    );

    expect(state.isTestCompleted(mock01.id), isTrue);
    expect(state.isTestLocked(mock02), isFalse);
  });

  test('Topic speed & accuracy telemetry identifies weak, slow, and fast-wrong traps', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState.instance;
    final mock01 = MockWbData.mockTests.firstWhere((t) => t.id == 'mock-wbcs-01');
    final q0 = mock01.questions[0];
    final q1 = mock01.questions[1];

    await state.saveTestAttempt(
      TestAttemptResult(
        test: mock01,
        selectedAnswers: {
          0: q0.correctIndex,
          1: (q1.correctIndex + 1) % 4, // wrong answer
        },
        markedForReview: const {},
        timeSpentSeconds: 70,
        questionTimeSeconds: const {0: 55, 1: 12}, // q0 slow & right, q1 fast (<20s) & wrong
      ),
    );

    expect(state.hasLiveTopicStats, isTrue);
    expect(state.slowestTopics.first.topic, q0.topic);
    expect(state.impulsiveTrapTopics.any((t) => t.topic == q1.topic && t.fastWrongCount >= 1), isTrue);

    final telemetry = state.buildCoachTelemetryPayload();
    expect(telemetry['weakestTopics'], isA<List>());
    expect(telemetry['slowestTopics'], isA<List>());
  });

  test('Official exam presets match WBP 85M, Food SI -0.33, and ANM/GNM Cat-2 115M', () {
    final wbp = MockWbData.examPresets.firstWhere((e) => e.slug == 'wbp-constable');
    expect(wbp.totalQuestions, 85);
    expect(wbp.effectiveTotalMarks, 85);

    final foodSi = MockWbData.examPresets.firstWhere((e) => e.slug == 'wbpsc-food-si');
    expect(foodSi.negativeMarks, 0.33);

    final anm = MockWbData.mockTests.firstWhere((t) => t.id == 'mock-anm-gnm-01');
    expect(anm.effectiveTotalMarks, 115);
    // q-anm-1 is Cat-1 (+1/-0.25), q-anm-2 is Cat-2 (+2/0)
    final cat1Idx = anm.questions.indexWhere((q) => q.format != 'category_2');
    final cat2Idx = anm.questions.indexWhere((q) => q.format == 'category_2');
    expect(cat1Idx, isNot(-1));
    expect(cat2Idx, isNot(-1));
    final res = TestAttemptResult(
      test: anm,
      selectedAnswers: {
        cat1Idx: (anm.questions[cat1Idx].correctIndex + 1) % 4, // -0.25
        cat2Idx: anm.questions[cat2Idx].correctIndex, // +2.0
      },
      markedForReview: const {},
      timeSpentSeconds: 90,
    );
    expect(res.score, closeTo(1.75, 0.01));
  });

  test('Difficulty tier badges and tests difficulty filter state work', () {
    final app = AppState.instance;
    final difficulties = app.mockTests.map((t) => t.difficulty).toSet();
    expect(difficulties.containsAll(['easy', 'moderate', 'hard']), isTrue);

    app.setTestsDifficultyFilter('hard');
    expect(app.testsDifficultyFilter, 'hard');
    final hardMocks =
        app.mockTests.where((t) => t.difficulty == app.testsDifficultyFilter);
    expect(hardMocks.any((t) => t.title.contains('Mock 02')), isTrue);

    app.setTestsDifficultyFilter('all');
    expect(app.testsDifficultyFilter, 'all');
  });

  test('Lazy-loaded empty MockTestSummary resolves questions on demand offline', () async {
    SharedPreferences.setMockInitialValues({});
    final app = AppState.instance;
    final emptyRemote = MockTestSummary(
      id: 'lazy-wbp-02',
      examSlug: 'wbp-constable',
      badge: 'WBP',
      title: 'WBP Constable Official Pattern Mock 02',
      testType: 'full_mock',
      difficulty: 'moderate',
      totalQuestions: 85,
      totalMarks: 85,
      durationMinutes: 60,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
      estimatedCutoff: 52.0,
      questions: const [],
    );

    final loaded = await app.ensureTestQuestionsLoaded(emptyRemote);
    expect(loaded.questions, isNotEmpty);
    expect(loaded.copyWith(difficulty: 'hard').difficulty, 'hard');
  });

  test('Window pagination state and dynamic exam preset list work safely offline', () {
    final app = AppState.instance;
    expect(app.exams.length, greaterThanOrEqualTo(6));
    expect(app.hasMoreMocksFor('wbcs-prelims'), isFalse);
    expect(app.isLoadingMoreMocks, isFalse);

    app.setTestsFilter('wbcs-prelims');
    expect(app.testsFilterSlug, 'wbcs-prelims');
    app.setTestsFilter('all');
  });

  test('Official historical cutoff archive covers all 6 WB exam slugs', () {
    final cutoffSlugs = MockWbData.historicalCutoffs.map((c) => c.examSlug).toSet();
    expect(
      cutoffSlugs.containsAll([
        'wbcs-prelims',
        'wbp-constable',
        'wbpsc-food-si',
        'wb-primary-tet',
        'wbpsc-clerkship',
        'anm-gnm',
      ]),
      isTrue,
    );
  });

  test('ANM/GNM 115-mark cutoff percentage divides by effectiveTotalMarks, not question count', () {
    final anm = MockWbData.mockTests.firstWhere((t) => t.examSlug == 'anm-gnm');
    final result = TestAttemptResult(
      test: anm,
      selectedAnswers: const {},
      markedForReview: const {},
      timeSpentSeconds: 60,
    );
    final cutoffPercent =
        (result.test.estimatedCutoff / result.test.effectiveTotalMarks.clamp(1, 999)) * 100;
    expect(result.test.effectiveTotalMarks, 115);
    expect(cutoffPercent, closeTo((anm.estimatedCutoff / 115) * 100, 0.01));
  });

  test('AppState tracks offline cached test IDs and latest attempt per test', () async {
    SharedPreferences.setMockInitialValues({});
    final app = AppState.instance;
    final sample = MockWbData.mockTests.first;
    final loaded = await app.ensureTestQuestionsLoaded(sample);
    expect(app.isTestCachedOffline(loaded.id), isTrue);

    final attempt = TestAttemptResult(
      test: loaded,
      selectedAnswers: {0: loaded.questions[0].correctIndex},
      markedForReview: const {},
      timeSpentSeconds: 42,
    );
    app.saveTestAttempt(attempt);
    final latest = app.latestAttemptFor(loaded.id);
    expect(latest, isNotNull);
    expect(latest!.timeSpentSeconds, 42);
  });

  test('ExamQuestion.formatSectionLabel normalizes raw slugs cleanly', () {
    expect(ExamQuestion.formatSectionLabel('general-studies'), 'General Studies');
    expect(ExamQuestion.formatSectionLabel('arithmetic'), 'Arithmetic');
    expect(ExamQuestion.formatSectionLabel('english-l2'), 'English L2');
    expect(ExamQuestion.formatSectionLabel('wb-gk'), 'WB GK');
    expect(ExamQuestion.formatSectionLabel('  '), 'General');
  });

  test('AppState.init loads local prefs quickly without blocking', () async {
    SharedPreferences.setMockInitialValues({});
    final sw = Stopwatch()..start();
    await AppState.instance.init();
    sw.stop();
    expect(sw.elapsedMilliseconds, lessThan(1500));
  });

  testWidgets('LiveTestScreen shows un-clipped full timer, bilingual switch & submit dialog on 360dp phone', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.setLanguage(StudyLanguage.bn);

    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final sample = MockWbData.mockTests.firstWhere((t) => t.questions.length >= 2);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: LiveTestScreen(test: sample),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    // Full countdown clock renders visibly with real width (never squished to empty pill)
    final clockFinder = find.textContaining(':');
    expect(clockFinder, findsWidgets);
    final clockRect = tester.getRect(clockFinder.first);
    expect(clockRect.width, greaterThanOrEqualTo(45.0));

    // Default Bengali text is visible
    expect(find.text(sample.questions.first.questionBn), findsOneWidget);

    // Toggle language pill -> English text renders live
    await tester.tap(find.text('EN'));
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.text(sample.questions.first.questionEn), findsOneWidget);

    // Tapping Submit opens safety confirmation dialog instead of exiting immediately
    await tester.tap(find.text('Submit'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Submit Mock Test?'), findsOneWidget);

    // Cancel and verify test screen remains mounted
    await tester.tap(find.text('Resume Test'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Submit Mock Test?'), findsNothing);
    expect(find.text(sample.questions.first.questionEn), findsOneWidget);
  });

  test('ExamQuestion.isMathSubject enables shortcuts ONLY for math subjects', () {
    const mathQ = ExamQuestion(
      id: 'm1',
      examSlug: 'wbpsc-food-si',
      sectionName: 'Arithmetic',
      topic: 'Percentage',
      format: 'numerical',
      difficulty: 'moderate',
      questionBn: 'bn',
      questionEn: 'en',
      optionsBn: ['a', 'b', 'c', 'd'],
      optionsEn: ['a', 'b', 'c', 'd'],
      correctIndex: 0,
      explanationBn: 'eb',
      explanationEn: 'ee',
      sourceTag: 'WB',
    );
    const gkQ = ExamQuestion(
      id: 'g1',
      examSlug: 'wbcs-prelims',
      sectionName: 'History',
      topic: 'Mughal Period',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'bn',
      questionEn: 'en',
      optionsBn: ['a', 'b', 'c', 'd'],
      optionsEn: ['a', 'b', 'c', 'd'],
      correctIndex: 0,
      explanationBn: 'eb',
      explanationEn: 'ee',
      sourceTag: 'WB',
    );
    const engQ = ExamQuestion(
      id: 'e1',
      examSlug: 'wbpsc-clerkship',
      sectionName: 'English',
      topic: 'Phrasal Verbs',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'bn',
      questionEn: 'en',
      optionsBn: ['a', 'b', 'c', 'd'],
      optionsEn: ['a', 'b', 'c', 'd'],
      correctIndex: 0,
      explanationBn: 'eb',
      explanationEn: 'ee',
      sourceTag: 'WB',
    );
    expect(mathQ.isMathSubject, isTrue);
    expect(gkQ.isMathSubject, isFalse);
    expect(engQ.isMathSubject, isFalse);
    expect(engQ.isEnglishSubject, isTrue);
    expect(engQ.effectiveQuestionLanguage(StudyLanguage.bn), StudyLanguage.en);
    expect(gkQ.effectiveQuestionLanguage(StudyLanguage.bn), StudyLanguage.bn);
  });

  test('TestAttemptResult.difficultyBreakdown computes Easy/Moderate/Hard stats accurately', () {
    const qEasy = ExamQuestion(
      id: 'd1', examSlug: 'wbcs-prelims', sectionName: 'History', topic: 'T1',
      format: 'mcq', difficulty: 'easy', questionBn: 'bn', questionEn: 'en1',
      optionsBn: ['a', 'b', 'c', 'd'], optionsEn: ['a', 'b', 'c', 'd'],
      correctIndex: 0, explanationBn: 'eb', explanationEn: 'ee', sourceTag: 'WB',
    );
    const qMod = ExamQuestion(
      id: 'd2', examSlug: 'wbcs-prelims', sectionName: 'Polity', topic: 'T2',
      format: 'mcq', difficulty: 'moderate', questionBn: 'bn', questionEn: 'en2',
      optionsBn: ['a', 'b', 'c', 'd'], optionsEn: ['a', 'b', 'c', 'd'],
      correctIndex: 1, explanationBn: 'eb', explanationEn: 'ee', sourceTag: 'WB',
    );
    const qHard = ExamQuestion(
      id: 'd3', examSlug: 'wbcs-prelims', sectionName: 'Economy', topic: 'T3',
      format: 'mcq', difficulty: 'hard', questionBn: 'bn', questionEn: 'en3',
      optionsBn: ['a', 'b', 'c', 'd'], optionsEn: ['a', 'b', 'c', 'd'],
      correctIndex: 2, explanationBn: 'eb', explanationEn: 'ee', sourceTag: 'WB',
    );
    final summary = MockWbData.mockTests.first.copyWith(questions: [qEasy, qMod, qHard]);
    final result = TestAttemptResult(
      test: summary,
      selectedAnswers: {0: 0, 1: 0}, // easy right, moderate wrong, hard skipped
      markedForReview: const {},
      timeSpentSeconds: 90,
    );
    final stats = result.difficultyBreakdown;
    expect(stats.length, 3);
    expect(stats[0].tier, 'easy');
    expect(stats[0].accuracyPercent, 100.0);
    expect(stats[1].tier, 'moderate');
    expect(stats[1].accuracyPercent, 0.0);
    expect(stats[2].tier, 'hard');
    expect(stats[2].attempted, 0);
  });

  test('Rich bilingual WB govt job alerts include qualification, vacancy & selection details', () {
    expect(MockWbData.alerts, isNotEmpty);
    for (final a in MockWbData.alerts) {
      expect(a.titleBn, isNotEmpty);
      expect(a.qualificationBn, isNotEmpty);
      expect(a.vacanciesLabel, isNotEmpty);
      expect(a.selectionBn, isNotEmpty);
    }
  });

  testWidgets('Android 3-button nav bar (48dp viewPadding) never overlaps Update modal or LiveTest bottom dock', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});

    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewPadding = const FakeViewPadding(bottom: 48.0);
    tester.view.padding = FakeViewPadding.zero;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewPadding();
      tester.view.resetPadding();
    });

    final sample = MockWbData.mockTests.firstWhere((t) => t.questions.length >= 2);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (ctx) => Stack(
            children: [
              LiveTestScreen(test: sample),
              Positioned(
                top: 0,
                left: 0,
                child: TextButton(
                  onPressed: () {
                    OtaUpdateService.showUpdateModal(
                      ctx,
                      const UpdateInfo(
                        currentVersion: '1.0.33',
                        latestVersion: '1.0.34',
                        releaseNotes: 'Android bottom bar safe-area polish.',
                        apkDownloadUrl: 'https://github.com/murmusuvash2-wq/Bengali-Exam-Sathi/releases/download/v1.0.34/app.apk',
                        hasUpdate: true,
                      ),
                    );
                  },
                  child: const Text('TriggerUpdate'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    // 1. LiveTestScreen bottom CTA bar clears 48dp Android 3-button nav bar (780 - 48 = 732)
    final nextRect = tester.getRect(find.text('Save & Next →'));
    expect(nextRect.bottom, lessThanOrEqualTo(732.0));

    // 2. Open Update Available modal and confirm Later / Update Now clear 48dp 3-button nav bar
    await tester.tap(find.text('TriggerUpdate'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Update Now'), findsOneWidget);
    final updateRect = tester.getRect(find.text('Update Now'));
    final laterRect = tester.getRect(find.text('Later'));
    expect(updateRect.bottom, lessThanOrEqualTo(732.0));
    expect(laterRect.bottom, lessThanOrEqualTo(732.0));
  });

  testWidgets('LoginScreen preserves Google & Guest options; Guest bypasses profile gate', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.signOut();

    bool authenticated = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: LoginScreen(onAuthenticated: () => authenticated = true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Continue with Google'), findsOneWidget);
    final guestBtn = find.text('Explore as Guest (Offline Sync Later)');
    expect(guestBtn, findsOneWidget);

    await tester.ensureVisible(guestBtn);
    await tester.tap(guestBtn);
    await tester.pump();

    expect(authenticated, isTrue);
    expect(AppState.instance.isGuest, isTrue);
    expect(AppState.instance.isLoggedIn, isTrue);
    expect(AppState.instance.needsProfileSetup, isFalse);
    await AppState.instance.signOut();
  });

  testWidgets('ProfileSetupScreen saves user profile above 48dp Android 3-button nav bar', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.signOut();
    await AppState.instance.setLanguage(StudyLanguage.bn);

    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewPadding = const FakeViewPadding(bottom: 48.0);
    tester.view.padding = FakeViewPadding.zero;
    addTearDown(() async {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewPadding();
      tester.view.resetPadding();
      await AppState.instance.signOut();
    });

    bool completed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: ProfileSetupScreen(onCompleted: () => completed = true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    final saveBtn = find.text('প্রোফাইল সেভ করে হোমে যান →');
    expect(saveBtn, findsOneWidget);
    expect(tester.getRect(saveBtn).bottom, lessThanOrEqualTo(732.0));

    await tester.enterText(find.byType(TextField).first, 'Suvash Murmu');
    await tester.tap(saveBtn);
    await tester.pump(const Duration(milliseconds: 50));

    expect(completed, isTrue);
    expect(AppState.instance.userName, 'Suvash Murmu');
    expect(AppState.instance.profileCompleted, isTrue);
  });

  test('createFreshQuickMock rotates unseen 10-question sprints across consecutive attempts', () async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.signOut();

    final sprint1 = AppState.instance.createFreshQuickMock(examSlug: 'wbcs-prelims');
    final sprint2 = AppState.instance.createFreshQuickMock(examSlug: 'wbcs-prelims');

    expect(sprint1.durationMinutes, 5);
    expect(sprint1.totalQuestions, 10);
    expect(sprint1.id, isNot(sprint2.id));

    final loaded1 = await AppState.instance.ensureTestQuestionsLoaded(sprint1);
    final loaded2 = await AppState.instance.ensureTestQuestionsLoaded(sprint2);

    expect(loaded1.questions.length, 10);
    expect(loaded2.questions.length, 10);

    final ids1 = loaded1.questions.map((q) => q.id).toSet();
    final ids2 = loaded2.questions.map((q) => q.id).toSet();
    expect(ids1.intersection(ids2), isEmpty);
  });

  testWidgets('SettingsScreen normalizes StudyLanguage.both and exposes Privacy & Delete controls', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.setLanguage(StudyLanguage.both);
    expect(AppState.instance.language, StudyLanguage.bn);

    await AppState.instance.setLanguage(StudyLanguage.en);
    await AppState.instance.enterAsGuest();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const SettingsScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('বাং + EN'), findsNothing);
    expect(find.text('In-App Exam Focus Lock'), findsOneWidget);
    expect(find.text('Auto DND During Mock Tests'), findsOneWidget);
    expect(find.text('Daily Study Reminder'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Privacy Policy & Terms'),
      200,
    );
    expect(find.text('Privacy Policy & Terms'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Reset Local Guest Data'),
      200,
    );
    expect(find.text('Reset Local Guest Data'), findsOneWidget);

    await AppState.instance.signOut();
  });

  test('TopicDrills, FocusReminderService & question report queue work cleanly offline', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('com.bengaliexamsathi.app/focus');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => true);
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    SharedPreferences.setMockInitialValues({});
    await AppState.instance.setLanguage(StudyLanguage.en);

    final topics = await AppState.instance.fetchTopicsForExam('wbcs-prelims');
    expect(topics, isNotEmpty);
    final drill = AppState.instance.createTopicDrillMock(
      examSlug: topics.first.examSlug,
      sectionName: topics.first.sectionName,
      topic: topics.first.topic,
      questionCount: topics.first.questionCount.clamp(5, 15),
    );
    expect(drill.id.startsWith(AppState.topicDrillPrefix), isTrue);
    final loadedDrill = await AppState.instance.ensureTestQuestionsLoaded(drill);
    expect(loadedDrill.questions, isNotEmpty);

    await FocusReminderService.instance.setDailyReminder(
      enabled: true,
      hour: 19,
      minute: 30,
    );
    expect(FocusReminderService.instance.reminderEnabled, isTrue);
    expect(FocusReminderService.instance.formattedReminderTime, '7:30 PM');

    final reportMsg = await AppState.instance.reportQuestionIssue(
      question: loadedDrill.questions.first,
      reason: 'Typo in option B',
    );
    expect(reportMsg, contains('Reported'));
  });

  testWidgets('PatternNotesScreen & TopicDrillsScreen render cleanly without Pattern jargon', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.setLanguage(StudyLanguage.en);
    await AppState.instance.setSelectedExam('wbcs-prelims', alsoFilterTests: true);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const PatternNotesScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('Pattern'), findsNothing);
    expect(find.text('Math Shortcuts & WB GK'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const TopicDrillsScreen(initialExamSlug: 'wbcs-prelims'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Topic Drills'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('StudyVault CA toggle switches EN/BN and InAppAdminScreen renders cleanly on 360dp', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.enterAsGuest();
    expect(AppState.instance.isAdmin, isFalse);

    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const StudyVaultScreen()),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('WB Duare Sarkar'), findsOneWidget);
    await tester.tap(find.text('বাং').last);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('দুয়ারে সরকার'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const InAppAdminScreen()),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Admin Studio'), findsOneWidget);
    expect(find.text('AI Generate 5 Qs'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await AppState.instance.signOut();
  });

  testWidgets('HomeScreen, TestsHub & Sathi Mentor fit cleanly on 360dp without AI labels or truncations', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.setLanguage(StudyLanguage.bn);
    await AppState.instance.setSelectedExam('wb-primary-tet', alsoFilterTests: true);

    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: HomeScreen(onSwitchTab: (_) {}, onOpenDrawer: () {}),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Exam Sathi'), findsOneWidget);
    expect(find.text('টার্গেট পরীক্ষা'), findsOneWidget);
    expect(find.text('বর্ণনামূলক মক টেস্ট'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const TestsHubScreen()),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('টপিক প্র্যাকটিস'), findsOneWidget);
    expect(find.text('বর্ণনামূলক মেনস অনুশীলন'), findsNothing);

    await AppState.instance.setSelectedExam('wbpsc-clerkship', alsoFilterTests: true);
    await tester.pump();
    expect(find.text('বর্ণনামূলক মেনস অনুশীলন'), findsOneWidget);

    await AppState.instance.setSelectedExam('wb-primary-tet', alsoFilterTests: true);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const AiSathiScreen()),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('AI Study Coach'), findsNothing);
    expect(find.text('WBCS & WBP Smart Coach'), findsNothing);
    expect(find.text('মেইনস মূল্যায়ন'), findsNothing);
    expect(find.textContaining('Primary TET'), findsWidgets);
  });
}
