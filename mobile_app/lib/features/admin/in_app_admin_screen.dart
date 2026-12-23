import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../shared/widgets.dart';

/// Role-gated In-App Admin Studio visible only to accounts in `public.admin_users`.
class InAppAdminScreen extends StatefulWidget {
  const InAppAdminScreen({super.key});

  @override
  State<InAppAdminScreen> createState() => _InAppAdminScreenState();
}

class _InAppAdminScreenState extends State<InAppAdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // Tab 1: Add / Generate Question
  String _examSlug = 'wbp-constable';
  String _sectionSlug = 'ga-gk';
  String _difficulty = 'moderate';
  String _format = 'mcq';
  final _topicCtrl = TextEditingController(text: 'West Bengal GK & Polity');
  final _qBnCtrl = TextEditingController();
  final _qEnCtrl = TextEditingController();
  final _optBnCtrls = List.generate(4, (_) => TextEditingController());
  final _optEnCtrls = List.generate(4, (_) => TextEditingController());
  final _expBnCtrl = TextEditingController();
  final _expEnCtrl = TextEditingController();
  final _sourceCtrl = TextEditingController(text: 'WB Exam Standard');
  int _correctIdx = 0;
  bool _savingQ = false;
  bool _generating = false;
  List<Map<String, dynamic>> _generated = const [];

  // Tab 2: Reports Queue
  List<Map<String, dynamic>> _reports = const [];
  bool _loadingReports = false;
  String _reportFilter = 'open';

  // Tab 3: Job Alert Publisher
  final _alertTitleEnCtrl = TextEditingController();
  final _alertTitleBnCtrl = TextEditingController();
  final _alertBodyCtrl = TextEditingController(text: 'WBPSC');
  final _alertSummaryEnCtrl = TextEditingController();
  final _alertSummaryBnCtrl = TextEditingController();
  final _alertDeadlineCtrl = TextEditingController(text: 'Apply Online');
  final _alertUrlCtrl = TextEditingController(text: 'https://psc.wb.gov.in');
  bool _savingAlert = false;

  static const _sections = [
    ('ga-gk', 'General Awareness / GK'),
    ('general-studies', 'General Studies'),
    ('wb-geography', 'WB Geography'),
    ('inm', 'Indian National Movement'),
    ('history', 'History'),
    ('polity-economy', 'Polity & Economy'),
    ('arithmetic', 'Arithmetic'),
    ('elementary-math', 'Elementary Math'),
    ('reasoning', 'Reasoning / GI'),
    ('english', 'English'),
    ('bengali-l1', 'Bengali'),
    ('cdp', 'Primary TET CDP'),
    ('evs', 'EVS'),
    ('life-science', 'Life Science (ANM/GNM)'),
    ('physical-science', 'Physical Science (ANM/GNM)'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadReports();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _topicCtrl.dispose();
    _qBnCtrl.dispose();
    _qEnCtrl.dispose();
    for (final c in _optBnCtrls) {
      c.dispose();
    }
    for (final c in _optEnCtrls) {
      c.dispose();
    }
    _expBnCtrl.dispose();
    _expEnCtrl.dispose();
    _sourceCtrl.dispose();
    _alertTitleEnCtrl.dispose();
    _alertTitleBnCtrl.dispose();
    _alertBodyCtrl.dispose();
    _alertSummaryEnCtrl.dispose();
    _alertSummaryBnCtrl.dispose();
    _alertDeadlineCtrl.dispose();
    _alertUrlCtrl.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _loadReports() async {
    setState(() => _loadingReports = true);
    final items = await AppState.instance.fetchQuestionReports(
      status: _reportFilter,
    );
    if (!mounted) return;
    setState(() {
      _reports = items;
      _loadingReports = false;
    });
  }

  Future<void> _publishManualQuestion() async {
    final qBn = _qBnCtrl.text.trim();
    final qEn = _qEnCtrl.text.trim();
    if (qBn.isEmpty && qEn.isEmpty) {
      _toast('Enter question text in Bengali or English first.');
      return;
    }
    final optsBn = List.generate(4, (i) {
      final b = _optBnCtrls[i].text.trim();
      final e = _optEnCtrls[i].text.trim();
      return b.isNotEmpty ? b : (e.isNotEmpty ? e : 'Option ${i + 1}');
    });
    final optsEn = List.generate(4, (i) {
      final e = _optEnCtrls[i].text.trim();
      final b = _optBnCtrls[i].text.trim();
      return e.isNotEmpty ? e : (b.isNotEmpty ? b : 'Option ${i + 1}');
    });

    setState(() => _savingQ = true);
    final err = await AppState.instance.adminPublishQuestion({
      'exam_slug': _examSlug,
      'section_slug': _sectionSlug,
      'topic': _topicCtrl.text.trim().isEmpty
          ? 'WB Exam Topic'
          : _topicCtrl.text.trim(),
      'question_format': _format,
      'difficulty': _difficulty == 'mixed' ? 'moderate' : _difficulty,
      'question_bn': qBn.isNotEmpty ? qBn : qEn,
      'question_en': qEn.isNotEmpty ? qEn : qBn,
      'options_bn': optsBn,
      'options_en': optsEn,
      'correct_index': _correctIdx,
      'explanation_bn': _expBnCtrl.text.trim().isNotEmpty
          ? _expBnCtrl.text.trim()
          : 'সঠিক উত্তরটি উপরে চিহ্নিত করা হয়েছে।',
      'explanation_en': _expEnCtrl.text.trim().isNotEmpty
          ? _expEnCtrl.text.trim()
          : 'Correct option is marked above.',
      'source_tag': _sourceCtrl.text.trim().isEmpty
          ? 'WB Exam Standard'
          : _sourceCtrl.text.trim(),
      'status': 'published',
    });
    if (!mounted) return;
    setState(() => _savingQ = false);

    if (err != null) {
      _toast('Error: $err');
      return;
    }
    _qBnCtrl.clear();
    _qEnCtrl.clear();
    for (final c in _optBnCtrls) {
      c.clear();
    }
    for (final c in _optEnCtrls) {
      c.clear();
    }
    _expBnCtrl.clear();
    _expEnCtrl.clear();
    setState(() => _correctIdx = 0);
    _toast('Published question live to Supabase!');
  }

  Future<void> _generateAiQuestions() async {
    setState(() => _generating = true);
    final res = await AppState.instance.adminGenerateMcqs(
      examSlug: _examSlug,
      sectionSlug: _sectionSlug,
      topic: _topicCtrl.text.trim().isEmpty
          ? 'WB Exam Topic'
          : _topicCtrl.text.trim(),
      difficulty: _difficulty,
      questionFormat: _format,
      count: 5,
    );
    if (!mounted) return;
    setState(() {
      _generating = false;
      _generated = res.questions;
    });
    _toast(
      res.error ?? 'Generated ${res.questions.length} verified bilingual MCQs.',
    );
  }

  Future<void> _publishGenerated(Map<String, dynamic> item) async {
    final err = await AppState.instance.adminPublishQuestion({
      'exam_slug': _examSlug,
      'section_slug': _sectionSlug,
      'topic': _topicCtrl.text.trim(),
      'question_format': _format,
      'difficulty': item['difficulty'] ?? 'moderate',
      'question_bn': item['question_bn'] ?? item['question_en'] ?? '',
      'question_en': item['question_en'] ?? item['question_bn'] ?? '',
      'options_bn': item['options_bn'] ?? const ['A', 'B', 'C', 'D'],
      'options_en': item['options_en'] ?? const ['A', 'B', 'C', 'D'],
      'correct_index': item['correct_index'] ?? 0,
      'explanation_bn': item['explanation_bn'] ?? '',
      'explanation_en': item['explanation_en'] ?? '',
      'source_tag': item['source_tag'] ?? 'WB Exam Standard',
      'status': 'published',
    });
    _toast(err ?? 'Published generated MCQ to live Question Bank!');
  }

  Future<void> _publishJobAlert() async {
    final titleEn = _alertTitleEnCtrl.text.trim();
    if (titleEn.isEmpty) {
      _toast('Enter notification title.');
      return;
    }
    setState(() => _savingAlert = true);
    final err = await AppState.instance.adminPublishJobAlert({
      'exam_slug': _examSlug,
      'conducting_body': _alertBodyCtrl.text.trim().isEmpty
          ? 'WB Govt'
          : _alertBodyCtrl.text.trim(),
      'title': titleEn,
      'title_bn': _alertTitleBnCtrl.text.trim().isNotEmpty
          ? _alertTitleBnCtrl.text.trim()
          : titleEn,
      'summary': _alertSummaryEnCtrl.text.trim().isNotEmpty
          ? _alertSummaryEnCtrl.text.trim()
          : titleEn,
      'summary_bn': _alertSummaryBnCtrl.text.trim().isNotEmpty
          ? _alertSummaryBnCtrl.text.trim()
          : titleEn,
      'last_date_label': _alertDeadlineCtrl.text.trim(),
      'official_url': _alertUrlCtrl.text.trim(),
      'status_badge': 'Form Out',
      'is_published': true,
    });
    if (!mounted) return;
    setState(() => _savingAlert = false);
    if (err != null) {
      _toast('Error: $err');
      return;
    }
    _alertTitleEnCtrl.clear();
    _alertTitleBnCtrl.clear();
    _alertSummaryEnCtrl.clear();
    _alertSummaryBnCtrl.clear();
    _toast('Published WB Job Alert live!');
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Studio'),
        actions: [
          TextButton.icon(
            onPressed: () async {
              final uri = Uri.parse(AppConfig.adminPanelUrl);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: const Text('Web Studio'),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Add / AI Qs'),
            Tab(text: 'Reports'),
            Tab(text: 'Job Alert'),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildQuestionTab(state),
            _buildReportsTab(),
            _buildAlertTab(state),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionTab(AppState state) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _examSlug,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Target Exam',
                    isDense: true,
                  ),
                  items: state.exams
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.slug,
                          child: Text(e.titleEn, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _examSlug = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _sectionSlug,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Subject / Section',
                    isDense: true,
                  ),
                  items: _sections
                      .map(
                        (s) => DropdownMenuItem(
                          value: s.$1,
                          child: Text(s.$2, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _sectionSlug = v);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _difficulty,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Difficulty',
                          isDense: true,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'easy', child: Text('Easy')),
                          DropdownMenuItem(
                            value: 'moderate',
                            child: Text('Moderate'),
                          ),
                          DropdownMenuItem(value: 'hard', child: Text('Hard')),
                          DropdownMenuItem(
                            value: 'mixed',
                            child: Text('Mixed (AI)'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _difficulty = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _format,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Format',
                          isDense: true,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'mcq', child: Text('MCQ')),
                          DropdownMenuItem(
                            value: 'multi_statement',
                            child: Text('Multi-Stmt'),
                          ),
                          DropdownMenuItem(
                            value: 'numerical',
                            child: Text('Math'),
                          ),
                          DropdownMenuItem(
                            value: 'category_2',
                            child: Text('Cat-2 (+2)'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _format = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _topicCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Chapter / Topic',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryCtaButton(
                        label: _generating ? 'Generating...' : 'AI Generate 5 Qs',
                        icon: Icons.auto_awesome_rounded,
                        height: 44,
                        onTap: _generating ? () {} : _generateAiQuestions,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (_generated.isNotEmpty) ...[
          const SizedBox(height: 12),
          for (var i = 0; i < _generated.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'AI Candidate ${i + 1}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryFor(context),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _publishGenerated(_generated[i]),
                          child: const Text('Publish Live'),
                        ),
                      ],
                    ),
                    Text(
                      '${_generated[i]['question_bn'] ?? ''}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_generated[i]['question_en'] ?? ''}',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ),
        ],
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Manual Question Publisher',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _qBnCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Question (বাংলা)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _qEnCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Question (English)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                for (var idx = 0; idx < 4; idx++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ChoiceChip(
                              label: Text(
                                'Option ${String.fromCharCode(65 + idx)}${_correctIdx == idx ? ' ✓' : ''}',
                              ),
                              selected: _correctIdx == idx,
                              onSelected: (_) => setState(() => _correctIdx = idx),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _optBnCtrls[idx],
                                decoration: InputDecoration(
                                  hintText: 'বাংলা ${String.fromCharCode(65 + idx)}',
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _optEnCtrls[idx],
                                decoration: InputDecoration(
                                  hintText: 'EN ${String.fromCharCode(65 + idx)}',
                                  isDense: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                TextField(
                  controller: _expBnCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Explanation (বাংলা)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _expEnCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Explanation (English)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _sourceCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Source Tag',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 14),
                PrimaryCtaButton(
                  label: _savingQ ? 'Publishing...' : 'Publish Question Live',
                  icon: Icons.check_circle_outline_rounded,
                  height: 46,
                  onTap: _savingQ ? () {} : _publishManualQuestion,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(
            children: [
              for (final f in ['open', 'fixed', 'dismissed'])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(f.toUpperCase()),
                    selected: _reportFilter == f,
                    onSelected: (_) {
                      setState(() => _reportFilter = f);
                      _loadReports();
                    },
                  ),
                ),
              const Spacer(),
              IconButton(
                onPressed: _loadReports,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loadingReports
              ? const AppCardSkeletonList(count: 3)
              : _reports.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('No flagged questions in this filter.'),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      itemCount: _reports.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final r = _reports[i];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${r['exam_slug'] ?? 'WB Exam'} • ${r['section_name'] ?? ''}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium,
                                    ),
                                    Text(
                                      '${r['status'] ?? 'open'}'.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.amberFor(context),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${r['reason'] ?? ''}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.wrongCrimson,
                                  ),
                                ),
                                if ((r['question_snapshot'] as String? ?? '')
                                    .isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    r['question_snapshot'] as String,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    TonalActionButton(
                                      label: 'Mark Fixed',
                                      height: 36,
                                      foregroundColor: AppColors.correctGreen,
                                      backgroundColor:
                                          AppColors.correctTintFor(context),
                                      onTap: () async {
                                        final err = await AppState.instance
                                            .resolveQuestionReport(
                                          reportId: r['id'].toString(),
                                          status: 'fixed',
                                        );
                                        _toast(err ?? 'Report marked Fixed.');
                                        _loadReports();
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    TonalActionButton(
                                      label: 'Dismiss',
                                      height: 36,
                                      onTap: () async {
                                        final err = await AppState.instance
                                            .resolveQuestionReport(
                                          reportId: r['id'].toString(),
                                          status: 'dismissed',
                                        );
                                        _toast(err ?? 'Report dismissed.');
                                        _loadReports();
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildAlertTab(AppState state) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Publish WB Govt Job Notification',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _alertBodyCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Conducting Body (WBPSC / WBPRB / WBBPE)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _alertTitleEnCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notification Title (English)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _alertTitleBnCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notification Title (বাংলা)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _alertSummaryEnCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Summary (English)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _alertSummaryBnCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Summary (বাংলা)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _alertDeadlineCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Deadline Badge',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _alertUrlCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Official Website URL',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 14),
                PrimaryCtaButton(
                  label: _savingAlert ? 'Publishing...' : 'Publish Job Alert Live',
                  icon: Icons.campaign_outlined,
                  height: 46,
                  onTap: _savingAlert ? () {} : _publishJobAlert,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
