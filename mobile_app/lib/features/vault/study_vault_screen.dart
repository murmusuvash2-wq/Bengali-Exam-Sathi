import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../ai_sathi/ai_sathi_screen.dart';
import '../shared/widgets.dart';
import '../tests/live_test_screen.dart';
import 'descriptive_exam_screen.dart';
import 'pattern_notes_screen.dart';

class StudyVaultScreen extends StatefulWidget {
  const StudyVaultScreen({super.key});

  @override
  State<StudyVaultScreen> createState() => _StudyVaultScreenState();
}

class _StudyVaultScreenState extends State<StudyVaultScreen> {
  final _tts = FlutterTts();
  int _activeTab = 0; // 0: Daily CA, 1: WB GK, 2: PDFs, 3: PET & Mains
  bool _speaking = false;

  // WBP PET/PMT Running Stopwatch
  Timer? _petTimer;
  int _petElapsedSec = 0;
  bool _petRunning = false;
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
    await _tts.setLanguage('bn-IN');
    final text = AppState.instance.todayCapsule.bulletsBn.join('. ');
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
    final tabs = ['Daily CA', 'WB GK', 'PDFs', 'PET & Mains'];
    final state = AppState.instance;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Row(
                  children: [
                    Text(
                      'Study Vault',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.indigoSoftTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Offline Ready',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.bengalIndigo,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 4 clean segmented tabs (zero clipping on 360dp phones)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.whisperHairline),
                  ),
                  child: Row(
                    children: List.generate(tabs.length, (i) {
                      final active = _activeTab == i;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _activeTab = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.bengalIndigo
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              tabs[i],
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: active ? Colors.white : AppColors.slateMuted,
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
                  duration: const Duration(milliseconds: 160),
                  switchInCurve: Curves.easeOutCubic,
                  child: Column(
                    key: ValueKey(_activeTab),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_activeTab == 0) _buildCurrentAffairsCard(context),
                      if (_activeTab == 1) _buildWbSpecialGrid(context),
                      if (_activeTab == 2) _buildPdfsSection(context, state),
                      if (_activeTab == 3) _buildPetAndMainsSection(context),
                      if (_activeTab == 0) ...[
                        const SizedBox(height: 18),
                        _buildWbSpecialGrid(context),
                        const SizedBox(height: 18),
                        _buildPdfsSection(context, state),
                      ],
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
    final capsule = AppState.instance.todayCapsule;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '● DAILY EXAM CAPSULE',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.saffronAccent,
                  ),
            ),
            const SizedBox(height: 4),
            Text(capsule.dateLabel, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ...List.generate(capsule.bulletsEn.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ${capsule.bulletsEn[i]}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      capsule.bulletsBn[i],
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                          ),
                    ),
                  ],
                ),
              );
            }),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _toggleAudioRead,
                    icon: Icon(_speaking ? Icons.stop_rounded : Icons.headphones),
                    label: Text(_speaking ? 'Stop Audio' : 'Audio Read'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => LiveTestScreen(
                            test: AppState.instance.mockTests.first,
                          ),
                        ),
                      );
                    },
                    child: const Text('Take CA Quiz'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWbSpecialGrid(BuildContext context) {
    final modules = [
      ('Math Chapter Shortcuts', 'Percentage, Time & Work, Boat Formulas', Icons.functions_rounded),
      ('Rivers, Parks & Festivals', 'Most Repeated WB & India GK Pattern', Icons.map_outlined),
      ('WBP PET/PMT Tracker', '1600m / 800m Run Timer', Icons.timer_outlined),
      ('Clerkship & WBCS Mains', 'Descriptive Mock & Guide', Icons.edit_note_rounded),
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
            mainAxisExtent: 148,
          ),
          itemBuilder: (_, i) {
            final item = modules[i];
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  if (i == 0) {
                    Navigator.push(
                      context,
                      smoothRoute(const PatternNotesScreen(initialTab: 0)),
                    );
                  } else if (i == 1) {
                    Navigator.push(
                      context,
                      smoothRoute(const PatternNotesScreen(initialTab: 1)),
                    );
                  } else if (i == 2) {
                    setState(() => _activeTab = 3);
                  } else {
                    Navigator.push(
                      context,
                      smoothRoute(const DescriptiveExamScreen()),
                    );
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(item.$3, color: AppColors.bengalIndigo),
                      const Spacer(),
                      Text(item.$1, style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 4),
                      Text(
                        item.$2,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 11.5),
                        maxLines: 2,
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
                child: const Icon(Icons.picture_as_pdf_outlined, color: AppColors.wrongCrimson),
              ),
              title: Text(pdf.title),
              subtitle: Text('${pdf.sizeLabel} • ${saved ? 'Saved Offline' : pdf.examTag}'),
              onTap: () {
                showModalBottomSheet<void>(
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
                            'Quick Revision Summary: এই নোটসের অধ্যায়ভিত্তিক শর্টকাট ফর্মুলা ও বাছাই করা GK পয়েন্ট এখন অ্যাপের Math & WB GK Pattern সেকশনে অফলাইনেই পড়তে পারবেন।',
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
                onPressed: () => state.togglePdfOffline(pdf.id),
                icon: Icon(
                  saved ? Icons.check_circle_outline : Icons.download_for_offline_outlined,
                  color: saved ? AppColors.correctGreen : AppColors.bengalIndigo,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPetAndMainsSection(BuildContext context) {
    final min = (_petElapsedSec ~/ 60).toString().padLeft(2, '0');
    final sec = (_petElapsedSec % 60).toString().padLeft(2, '0');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                      color: AppColors.bengalIndigo,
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
    );
  }
}
