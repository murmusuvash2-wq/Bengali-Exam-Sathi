import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../ai_sathi/ai_sathi_screen.dart';
import '../shared/widgets.dart';
import '../tests/live_test_screen.dart';
import '../tests/revision_hub_screen.dart';
import 'descriptive_exam_screen.dart';
import 'pattern_notes_screen.dart';

class StudyVaultScreen extends StatefulWidget {
  const StudyVaultScreen({super.key});

  @override
  State<StudyVaultScreen> createState() => _StudyVaultScreenState();
}

class _StudyVaultScreenState extends State<StudyVaultScreen> {
  final _tts = FlutterTts();
  int _activeTab = 0; // 0: Daily CA, 1: Exam Notes, 2: PDFs, 3: Mains & PET
  bool _speaking = false;

  // WBP PET/PMT Running Stopwatch
  Timer? _petTimer;
  int _petElapsedSec = 0;
  bool _petRunning = false;
  int _selectedCaDay = 0;
  bool _caInBengali = false;
  final _mainsController = TextEditingController();

  @override
  void dispose() {
    _tts.stop();
    _petTimer?.cancel();
    _mainsController.dispose();
    super.dispose();
  }

  Future<void> _toggleAudioRead() async {
    if (_speaking) {
      await _tts.stop();
      setState(() => _speaking = false);
      return;
    }
    setState(() => _speaking = true);
    final feed = AppState.instance.currentAffairsFeed;
    final capsule = feed[_selectedCaDay.clamp(0, feed.length - 1)];
    final useBn = _caInBengali && capsule.bulletsBn.isNotEmpty;
    await _tts.setLanguage(useBn ? 'bn-IN' : 'en-IN');
    final text = (useBn ? capsule.bulletsBn : capsule.bulletsEn).join('. ');
    await _tts.speak(text);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
  }

  void _togglePetStopwatch() {
    if (_petRunning) {
      _petTimer?.cancel();
      setState(() => _petRunning = false);
    } else {
      setState(() => _petRunning = true);
      _petTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _petElapsedSec++);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final showDescriptive = state.activeExamHasDescriptive;
        final showPet = state.selectedExamSlug == 'wbp-constable';
        final hasExtraTab = showDescriptive || showPet;
        final tabs = [
          'Daily CA',
          'Exam Notes',
          'PDFs',
          if (showDescriptive) 'Mains',
          if (!showDescriptive && showPet) 'PET Timer',
        ];
        final activeTab = _activeTab.clamp(0, tabs.length - 1);
        final subtitle = hasExtraTab
            ? state.tr(
                showDescriptive
                    ? 'কারেন্ট অ্যাফেয়ার্স • নোটস • পিডিএফ • মেইনস'
                    : 'কারেন্ট অ্যাফেয়ার্স • নোটস • পিডিএফ • PET',
                showDescriptive
                    ? 'Daily CA • Exam Notes • PDFs • Mains'
                    : 'Daily CA • Exam Notes • PDFs • PET Timer',
              )
            : state.tr(
                'কারেন্ট অ্যাফেয়ার্স • নোটস • পিডিএফ',
                'Daily CA • Exam Notes • PDFs',
              );

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.tr('স্টাডি হাব', 'Study Hub'),
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.indigoTintFor(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Offline Ready',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.primaryFor(context),
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 4 accessible segmented tabs (48dp touch area + zero clipping on 360dp phones)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderFor(context)),
                  ),
                  child: Row(
                    children: List.generate(tabs.length, (i) {
                      final active = activeTab == i;
                      final reduceMotion =
                          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
                      return Expanded(
                        child: Semantics(
                          button: true,
                          selected: active,
                          label: tabs[i],
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => setState(() => _activeTab = i),
                            child: AnimatedContainer(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 160),
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.bengalIndigo
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  tabs[i],
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: active
                                            ? Colors.white
                                            : AppColors.mutedFor(context),
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 16),

                AnimatedSwitcher(
                  duration: (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
                      ? Duration.zero
                      : const Duration(milliseconds: 160),
                  switchInCurve: Curves.easeOutCubic,
                  child: Column(
                    key: ValueKey(activeTab),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (activeTab == 0) _buildCurrentAffairsCard(context),
                      if (activeTab == 1) _buildWbSpecialGrid(context, state),
                      if (activeTab == 2) _buildPdfsSection(context, state),
                      if (activeTab == 3 && (showDescriptive || showPet))
                        _buildPetAndMainsSection(
                          context,
                          showPet: showPet,
                          showDescriptive: showDescriptive,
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

  Widget _buildCurrentAffairsCard(BuildContext context) {
    final feed = AppState.instance.currentAffairsFeed;
    final idx = _selectedCaDay.clamp(0, feed.length - 1);
    final capsule = feed[idx];
    final bullets =
        (_caInBengali && capsule.bulletsBn.isNotEmpty)
            ? capsule.bulletsBn
            : capsule.bulletsEn;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '● DAILY EXAM CAPSULE',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: AppColors.amberFor(context),
                        ),
                  ),
                ),
                if (capsule.bulletsBn.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: AppColors.indigoTintFor(context),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final entry in [(false, 'EN'), (true, 'বাং')])
                          GestureDetector(
                            onTap: () =>
                                setState(() => _caInBengali = entry.$1),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _caInBengali == entry.$1
                                    ? AppColors.primaryFor(context)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                entry.$2,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: _caInBengali == entry.$1
                                      ? Colors.white
                                      : AppColors.primaryFor(context),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                if (feed.length > 1) ...[
                  const SizedBox(width: 8),
                  Text(
                    '${idx + 1}/${feed.length} Days',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ],
            ),
            if (feed.length > 1) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: feed.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final dayPart = feed[i].dateLabel.split('•').first.trim();
                    return ChoiceChip(
                      label: Text(i == 0 ? 'Latest ($dayPart)' : dayPart),
                      selected: idx == i,
                      onSelected: (_) => setState(() => _selectedCaDay = i),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(capsule.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              capsule.dateLabel,
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 12),
            ...List.generate(bullets.length, (i) {
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: i < bullets.length - 1
                      ? Border(
                          bottom: BorderSide(color: AppColors.borderFor(context)),
                        )
                      : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.indigoTintFor(context),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        (i + 1).toString().padLeft(2, '0'),
                        style: AppTheme.monoStyle(
                          size: 11.5,
                          weight: FontWeight.w700,
                          color: AppColors.primaryFor(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        bullets[i],
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: 14.5,
                              height: 1.5,
                            ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TonalActionButton(
                    label: _speaking ? 'Stop Audio' : 'Audio Read',
                    icon: _speaking ? Icons.stop_rounded : Icons.headphones,
                    height: 44,
                    onTap: _toggleAudioRead,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryCtaButton(
                    label: 'Take CA Quiz',
                    height: 44,
                    onTap: () {
                      Navigator.push(
                        context,
                        smoothRoute(
                          LiveTestScreen(
                            test: AppState.instance.dailySpeedQuizTest,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWbSpecialGrid(BuildContext context, AppState state) {
    final showDescriptive = state.activeExamHasDescriptive;
    final showPet = state.selectedExamSlug == 'wbp-constable';
    final modules = [
      (
        'Math Chapter Shortcuts',
        'Percentage, Time & Work, Boat Formulas',
        Icons.functions_rounded,
        () => Navigator.push(
              context,
              smoothRoute(const PatternNotesScreen(initialTab: 0)),
            ),
      ),
      (
        'Rivers, Parks & Festivals',
        'Most Repeated WB & India GK Notes',
        Icons.map_outlined,
        () => Navigator.push(
              context,
              smoothRoute(const PatternNotesScreen(initialTab: 1)),
            ),
      ),
      if (showPet)
        (
          'WBP PET/PMT Tracker',
          '1600m / 800m Run Timer',
          Icons.timer_outlined,
          () => setState(() => _activeTab = 3),
        )
      else if (showDescriptive)
        (
          'Clerkship & WBCS Mains',
          'Descriptive Mock & Guide',
          Icons.edit_note_rounded,
          () => Navigator.push(
                context,
                smoothRoute(const DescriptiveExamScreen()),
              ),
        )
      else
        (
          'Saved & Wrong Revision',
          'Revise Bookmarked & Weak Qs',
          Icons.bookmarks_outlined,
          () => Navigator.push(
                context,
                smoothRoute(const RevisionHubScreen()),
              ),
        ),
      (
        'Official Cutoff Archive',
        'Previous Year Category Cutoffs',
        Icons.analytics_outlined,
        () => showCutoffArchiveSheet(
              context,
              focusExamSlug: state.selectedExamSlug,
            ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('West Bengal Special Zones', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: modules.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 164,
          ),
          itemBuilder: (_, i) {
            final item = modules[i];
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: item.$4,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(item.$3, color: AppColors.primaryFor(context)),
                      const Spacer(),
                      Text(
                        item.$1,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.$2,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 11.5),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPdfsSection(BuildContext context, AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Downloadable Revision PDFs', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        ...state.pdfNotes.map((pdf) {
          final saved = state.downloadedPdfIds.contains(pdf.id);
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              leading: CircleAvatar(
                backgroundColor: AppColors.wrongTintFor(context),
                child: Icon(Icons.picture_as_pdf_outlined, color: AppColors.wrongFor(context)),
              ),
              title: Text(pdf.title),
              subtitle: Text('${pdf.sizeLabel} • ${saved ? 'Saved Offline' : pdf.examTag}'),
              onTap: () {
                showAppModalSheet<void>(
                  context: context,
                  builder: (ctx) => SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(pdf.title, style: Theme.of(ctx).textTheme.titleLarge),
                          const SizedBox(height: 6),
                          Text(
                            '${pdf.examTag} • ${pdf.sizeLabel}',
                            style: Theme.of(ctx).textTheme.labelMedium,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Quick Revision Summary: এই নোটসের অধ্যায়ভিত্তিক শর্টকাট ফর্মুলা ও বাছাই করা GK পয়েন্ট এখন অ্যাপের Math Shortcuts & WB GK সেকশনে অফলাইনেই পড়তে পারবেন।',
                            style: Theme.of(ctx).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                Navigator.push(
                                  context,
                                  smoothRoute(
                                    PatternNotesScreen(
                                      initialTab: pdf.id == 'pdf-2' ? 0 : 1,
                                    ),
                                  ),
                                );
                              },
                              child: const Text('Open Offline Notes Reader →'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              trailing: IconButton(
                tooltip: saved ? 'Remove offline PDF' : 'Save PDF offline',
                onPressed: () => state.togglePdfOffline(pdf.id),
                icon: Icon(
                  saved ? Icons.check_circle_outline : Icons.download_for_offline_outlined,
                  color: saved ? AppColors.correctFor(context) : AppColors.primaryFor(context),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPetAndMainsSection(
    BuildContext context, {
    required bool showPet,
    required bool showDescriptive,
  }) {
    final min = (_petElapsedSec ~/ 60).toString().padLeft(2, '0');
    final sec = (_petElapsedSec % 60).toString().padLeft(2, '0');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showPet)
          Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('WBP Constable PET Run Timer', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'Target: 1600m in 6m 30s (Male) • 800m in 4m 00s (Female)',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    '$min:$sec',
                    style: AppTheme.monoStyle(
                      size: 38,
                      weight: FontWeight.w800,
                      color: AppColors.primaryFor(context),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _togglePetStopwatch,
                        child: Text(_petRunning ? 'Pause Run' : 'Start Run'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () {
                        _petTimer?.cancel();
                        setState(() {
                          _petRunning = false;
                          _petElapsedSec = 0;
                        });
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (showDescriptive) ...[
          const SizedBox(height: 14),
          Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('WBCS Mains / Clerkship Part-II Grader', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        smoothRoute(const DescriptiveExamScreen()),
                      );
                    },
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: const Text('Open Timed Descriptive Mock & Model Answers'),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _mainsController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Paste your English/Bengali Report, Précis, or Translation for Mentor review...',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    final text = _mainsController.text.trim();
                    if (text.isEmpty) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => AiSathiScreen(
                          initialPrompt: 'Evaluate this WBCS/Clerkship descriptive answer out of 10:\n$text',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.rate_review_outlined),
                  label: const Text('Evaluate with Sathi Mentor'),
                ),
              ],
            ),
          ),
        ),
        ],
      ],
    );
  }
}
