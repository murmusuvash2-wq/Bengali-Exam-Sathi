import 'package:flutter_test/flutter_test.dart';
import 'package:bengali_exam_sathi/data/mock_wb_data.dart';
import 'package:bengali_exam_sathi/data/models/exam_models.dart';

void main() {
  test('WBCS negative marking calculation is exact (+1.0 / -0.33)', () {
    final testSummary = MockWbData.mockTests.first;
    // 2 correct, 1 wrong, rest skipped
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

  test('Primary TET preset has zero negative marking', () {
    final tet = MockWbData.examPresets.firstWhere(
      (e) => e.slug == 'wb-primary-tet',
    );
    expect(tet.totalQuestions, 150);
    expect(tet.negativeMarks, 0.0);
  });
}
