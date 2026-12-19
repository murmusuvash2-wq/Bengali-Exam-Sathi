import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/theme.dart';
import '../../data/mock_wb_data.dart';
import '../../data/models/exam_models.dart';
import '../ai_sathi/ai_sathi_screen.dart';
import '../shared/widgets.dart';

/// Interactive Descriptive Exam Mock & Step-by-Step Writing Guide
/// Covers WBPSC Clerkship Part-II & WBCS Mains: Report Writing, Précis (সারাংশ), and Translation.
class DescriptiveExamScreen extends StatefulWidget {
  final int initialIndex;

  const DescriptiveExamScreen({super.key, this.initialIndex = 0});

  @override
  State<DescriptiveExamScreen> createState() => _DescriptiveExamScreenState();
}

class _DescriptiveExamScreenState extends State<DescriptiveExamScreen> {
  late int _selectedIdx;
  final _draftController = TextEditingController();
  Timer? _timer;
  bool _timerRunning = false;
  bool _submitted = false;
  late int _remainingSeconds;
  final Set<int> _checkedCriteria = {};

  List<DescriptivePrompt> get _prompts => MockWbData.descriptivePrompts;
  DescriptivePrompt get _activePrompt => _prompts[_selectedIdx];
  List<String> _checklistLines(DescriptivePrompt p) => p.formatChecklist
      .split('\n')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  @override
  void initState() {
    super.initState();
    _selectedIdx = widget.initialIndex.clamp(0, _prompts.length - 1);
    _remainingSeconds = _activePrompt.durationMinutes * 60;
    _draftController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _draftController.dispose();
    super.dispose();
  }

  void _selectPrompt(int idx) {
    _timer?.cancel();
    setState(() {
      _selectedIdx = idx;
      _timerRunning = false;
      _submitted = false;
      _checkedCriteria.clear();
      _draftController.clear();
      _remainingSeconds = _prompts[idx].durationMinutes * 60;
    });
  }

  void _toggleTimer() {
    HapticFeedback.selectionClick();
    if (_timerRunning) {
      _timer?.cancel();
      setState(() => _timerRunning = false);
      return;
    }
    setState(() => _timerRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        t.cancel();
        setState(() {
          _remainingSeconds = 0;
          _timerRunning = false;
          _submitted = true;
        });
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _timerRunning = false;
      _remainingSeconds = _activePrompt.durationMinutes * 60;
    });
  }

  int get _wordCount {
    final text = _draftController.text.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  }

  String _formatTime(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final prompt = _activePrompt;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Descriptive Exam & Guide'),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 12),
              child: LanguageTogglePill(),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Timed Mock Practice'),
              Tab(text: 'How to Write & Model'),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              // Prompt Picker Strip
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  border: Border(
                    bottom: BorderSide(color: AppColors.whisperHairline),
                  ),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(_prompts.length, (i) {
                      final p = _prompts[i];
                      final selected = i == _selectedIdx;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${p.typeLabel} (${p.maxMarks}M)'),
                          selected: selected,
                          onSelected: (_) => _selectPrompt(i),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildPracticeTab(prompt),
                    _buildGuideAndModelTab(prompt),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPracticeTab(DescriptivePrompt prompt) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Timer & Word Counter Strip
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.indigoTintFor(context),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer_outlined, color: AppColors.primaryFor(context), size: 20),
                  const SizedBox(width: 6),
                  Text(
                    _formatTime(_remainingSeconds),
                    style: AppTheme.monoStyle(
                      size: 16,
                      weight: FontWeight.w700,
                      color: _remainingSeconds < 120
                          ? AppColors.wrongFor(context)
                          : AppColors.primaryFor(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: _toggleTimer,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: const Size(0, 44),
                    ),
                    child: Text(_timerRunning ? 'Pause' : 'Start Timer'),
                  ),
                  IconButton(
                    onPressed: _resetTimer,
                    tooltip: 'Reset Timer',
                    icon: const Icon(Icons.restart_alt_rounded, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Words: $_wordCount • ${prompt.wordLimitHint}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryFor(context),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Question Prompt Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.saffronTintFor(context),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${prompt.examTag} • ${prompt.maxMarks} Marks',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.amberFor(context),
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(prompt.title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  prompt.promptText,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Writing Pad
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Answer Sheet (খাতা)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _draftController,
                  maxLines: 9,
                  minLines: 7,
                  decoration: const InputDecoration(
                    hintText:
                        'এখানে রিপোর্ট, সারাংশ (১/৩ শব্দে) বা অনুবাদ লিখুন... (Type your structured response here)',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _timer?.cancel();
                          setState(() {
                            _timerRunning = false;
                            _submitted = true;
                          });
                        },
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Submit & Compare Model'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final draft = _draftController.text.trim();
                      if (draft.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('অনুগ্রহ করে প্রথমে আপনার উত্তরটি লিখুন।'),
                          ),
                        );
                        return;
                      }
                      Navigator.push(
                        context,
                        smoothRoute(
                          AiSathiScreen(
                            initialPrompt:
                                'Evaluate this ${prompt.examTag} ${prompt.typeLabel} (${prompt.maxMarks} marks) answer and suggest improvements:\n\nQuestion: ${prompt.title}\n\nMy Draft ($_wordCount words):\n$draft',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.rate_review_outlined),
                    label: const Text('Check Structure with Sathi Mentor'),
                  ),
                ),
              ],
            ),
          ),
        ),

        if (_submitted) ...[
          const SizedBox(height: 14),
          _buildSelfCheckAndModelCard(prompt),
        ],
      ],
    );
  }

  Widget _buildGuideAndModelTab(DescriptivePrompt prompt) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AppColors.indigoTintFor(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${prompt.typeLabel} লেখার ও নম্বর পাওয়ার নিয়ম',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.primaryFor(context),
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '• Target Exam: ${prompt.examTag}\n'
                  '• Full Marks: ${prompt.maxMarks} • Ideal Length: ${prompt.wordLimitHint}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.inkFor(context),
                      ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mandatory Format Checklist',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                ..._checklistLines(prompt).map(
                  (rule) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: AppColors.correctGreen,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            rule,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  height: 1.45,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildModelBox(prompt),
      ],
    );
  }

  Widget _buildSelfCheckAndModelCard(DescriptivePrompt prompt) {
    final rules = _checklistLines(prompt);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: AppColors.saffronTintFor(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Self-Check Scoring Sheet (${_checkedCriteria.length}/${rules.length} Rules Met)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.inkFor(context),
                      ),
                ),
                const SizedBox(height: 6),
                ...List.generate(rules.length, (i) {
                  return CheckboxListTile(
                    value: _checkedCriteria.contains(i),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      rules[i],
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.inkFor(context),
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                    ),
                    onChanged: (v) {
                      setState(() {
                        if (v == true) {
                          _checkedCriteria.add(i);
                        } else {
                          _checkedCriteria.remove(i);
                        }
                      });
                    },
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildModelBox(prompt),
      ],
    );
  }

  Widget _buildModelBox(DescriptivePrompt prompt) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.menu_book_rounded, color: AppColors.bengalIndigo),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Official Style Model Answer',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            SelectableText(
              prompt.modelAnswer,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    height: 1.6,
                    fontSize: 15,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
