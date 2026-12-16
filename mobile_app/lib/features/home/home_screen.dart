import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/mock_wb_data.dart';
import '../../data/models/exam_models.dart';
import '../alerts/wb_alerts_screen.dart';
import '../alerts/settings_screen.dart';
import '../shared/widgets.dart';
import '../tests/live_test_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onSwitchTab;

  const HomeScreen({super.key, required this.onSwitchTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';

  void _openExamPicker() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(
              'Select Target WB Govt Exam',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ...MockWbData.examPresets.map((preset) {
              final selected = preset.slug == AppState.instance.selectedExamSlug;
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                selected: selected,
                leading: const Icon(Icons.school_outlined),
                title: Text('${preset.titleEn} (${preset.titleBn})'),
                subtitle: Text(
                  '${preset.conductingBody} • ${preset.totalQuestions} Qs • -${preset.negativeMarks} Neg',
                ),
                trailing: selected ? const Icon(Icons.check_circle) : null,
                onTap: () {
                  AppState.instance.setSelectedExam(preset.slug);
                  Navigator.pop(ctx);
                },
              );
            }),
          ],
        );
      },
    );
  }

  void _startQuickMock(BuildContext context) {
    final targetTest = MockWbData.mockTests.firstWhere(
      (t) => t.examSlug == AppState.instance.selectedExamSlug,
      orElse: () => MockWbData.mockTests.first,
    );
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => LiveTestScreen(test: targetTest),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final preset = state.activePreset;
        final filteredPresets = MockWbData.examPresets.where((e) {
          if (_searchQuery.isEmpty) return true;
          final q = _searchQuery.toLowerCase();
          return e.titleEn.toLowerCase().contains(q) ||
              e.subtitle.toLowerCase().contains(q) ||
              e.conductingBody.toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              children: [
                // Top App Bar
                Row(
                  children: [
                    const BrandLogoIcon(size: 34, radius: 9),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bengali Exam Sathi',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          InkWell(
                            onTap: _openExamPicker,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    color: AppColors.saffronAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${preset.titleEn} 2026',
                                  style: Theme.of(context).textTheme.labelMedium,
                                ),
                                const Icon(Icons.keyboard_arrow_down, size: 16),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const LanguageTogglePill(),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'WB Exam Alerts',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const WbAlertsScreen(),
                          ),
                        );
                      },
                      icon: const Badge(
                        smallSize: 8,
                        backgroundColor: AppColors.wrongCrimson,
                        child: Icon(Icons.notifications_none_rounded),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Settings & Updates',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Search Bar
                TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: const InputDecoration(
                    hintText: 'Search WBCS PYP, Food SI, WB GK...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 16),

                // Hero Readiness & Streak Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 82,
                          height: 82,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: 0.68,
                                strokeWidth: 8,
                                backgroundColor: AppColors.indigoSoftTint,
                                color: AppColors.bengalIndigo,
                                strokeCap: StrokeCap.round,
                              ),
                              Text(
                                '68%',
                                style: AppTheme.monoStyle(
                                  size: 18,
                                  weight: FontWeight.w700,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.saffronSoftTint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '🔥 ${state.streakDays} Days Streak',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(color: AppColors.reviewAmber),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${preset.titleEn} Target',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Today's Goal: ${state.dailyAnswered} / ${state.dailyGoal} Qs",
                                style: AppTheme.monoStyle(
                                  size: 12,
                                  color: AppColors.slateMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: (state.dailyAnswered / state.dailyGoal)
                                      .clamp(0.0, 1.0),
                                  minHeight: 5,
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () => _startQuickMock(context),
                                  child: const Text('Resume Practice →'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Daily Micro-Learning
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daily Micro-Learning',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      'Updated 6:00 AM',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _MicroActionCard(
                        badge: '5 mins • Bilingual',
                        title: 'Daily 10-Q Speed Quiz',
                        buttonLabel: 'Start',
                        isPrimary: true,
                        onTap: () => _startQuickMock(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MicroActionCard(
                        badge: '8 Capsules Ready',
                        title: "Today's WB Current Affairs",
                        buttonLabel: 'Read Now',
                        isPrimary: false,
                        onTap: () => widget.onSwitchTab(3),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Target WB Exams Grid (no text truncation!)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Target WB Exams',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () => widget.onSwitchTab(1),
                      child: const Text('See All >'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredPresets.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.85,
                  ),
                  itemBuilder: (context, index) {
                    final exam = filteredPresets[index];
                    return _ExamGridTile(
                      exam: exam,
                      isSelected: exam.slug == state.selectedExamSlug,
                      onTap: () {
                        state.setSelectedExam(exam.slug);
                        widget.onSwitchTab(1);
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Upcoming WB Exam Alert Banner
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.wrongTint,
                      child: const Icon(
                        Icons.campaign_rounded,
                        color: AppColors.wrongCrimson,
                      ),
                    ),
                    title: const Text('WBPSC Clerkship Form & Syllabus Update'),
                    subtitle: const Text('Last Date: 28 May • Part I & II'),
                    trailing: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const WbAlertsScreen(),
                          ),
                        );
                      },
                      child: const Text('View'),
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

class _MicroActionCard extends StatelessWidget {
  final String badge;
  final String title;
  final String buttonLabel;
  final bool isPrimary;
  final VoidCallback onTap;

  const _MicroActionCard({
    required this.badge,
    required this.title,
    required this.buttonLabel,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isPrimary ? AppColors.indigoSoftTint : AppColors.saffronSoftTint,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              badge,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isPrimary
                        ? AppColors.bengalIndigo
                        : AppColors.reviewAmber,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.charcoalInk,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: isPrimary
                  ? ElevatedButton(onPressed: onTap, child: Text(buttonLabel))
                  : OutlinedButton(onPressed: onTap, child: Text(buttonLabel)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExamGridTile extends StatelessWidget {
  final WbExamPreset exam;
  final bool isSelected;
  final VoidCallback onTap;

  const _ExamGridTile({
    required this.exam,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : AppColors.whisperHairline,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.indigoSoftTint
                    : AppColors.saffronSoftTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.menu_book_rounded,
                size: 18,
                color: isSelected
                    ? AppColors.bengalIndigo
                    : AppColors.saffronAccent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exam.titleEn,
                    style: Theme.of(context).textTheme.labelLarge,
                    maxLines: 2,
                  ),
                  Text(
                    exam.subtitle,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontSize: 11.5,
                        ),
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
