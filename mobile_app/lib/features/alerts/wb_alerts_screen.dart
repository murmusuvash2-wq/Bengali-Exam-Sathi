import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../shared/widgets.dart';
import '../tests/live_test_screen.dart';

class WbAlertsScreen extends StatefulWidget {
  const WbAlertsScreen({super.key});

  @override
  State<WbAlertsScreen> createState() => _WbAlertsScreenState();
}

class _WbAlertsScreenState extends State<WbAlertsScreen> {
  String _filter = 'All';

  Future<void> _openOfficialPortal(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    final isSafeHttp = uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    if (!isSafeHttp || !(await canLaunchUrl(uri))) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open official portal URL on this device.'),
          ),
        );
      }
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _openFullNotificationSheet(
    BuildContext context,
    AppState state,
    WbExamAlert alert,
  ) {
    final isBn = state.language == StudyLanguage.bn;
    final title = (isBn && alert.titleBn.isNotEmpty) ? alert.titleBn : alert.title;
    final summary = (isBn && alert.summaryBn.isNotEmpty) ? alert.summaryBn : alert.summary;
    final qual = (isBn && alert.qualificationBn.isNotEmpty)
        ? alert.qualificationBn
        : alert.qualificationEn;
    final sel = (isBn && alert.selectionBn.isNotEmpty)
        ? alert.selectionBn
        : alert.selectionEn;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _StatusBadge(status: alert.statusBadge),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      alert.body,
                      style: Theme.of(ctx).textTheme.labelMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(title, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(summary, style: Theme.of(ctx).textTheme.bodyMedium),
              const SizedBox(height: 14),
              if (qual.isNotEmpty)
                _DetailRow(
                  label: isBn ? 'শিক্ষাগত যোগ্যতা' : 'Qualification',
                  value: qual,
                ),
              if (alert.vacanciesLabel.isNotEmpty || alert.ageLimitLabel.isNotEmpty)
                _DetailRow(
                  label: isBn ? 'শূন্যপদ ও বয়সসীমা' : 'Vacancies & Age Limit',
                  value: [alert.vacanciesLabel, alert.ageLimitLabel]
                      .where((s) => s.isNotEmpty)
                      .join(' • '),
                ),
              if (alert.feeLabel.isNotEmpty)
                _DetailRow(
                  label: isBn ? 'আবেদন ফি' : 'Application Fee',
                  value: alert.feeLabel,
                ),
              if (sel.isNotEmpty)
                _DetailRow(
                  label: isBn ? 'নির্বাচন প্রক্রিয়া' : 'Selection Process',
                  value: sel,
                ),
              _DetailRow(
                label: isBn ? 'গুরুত্বপূর্ণ তারিখ' : 'Important Dates',
                value: isBn
                    ? '${alert.deadlineLabel} • পরীক্ষা: ${alert.examDateLabel}'
                    : '${alert.deadlineLabel} • Exam: ${alert.examDateLabel}',
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TonalActionButton(
                      label: isBn ? 'অফিসিয়াল পোর্টাল' : 'Official Portal',
                      icon: Icons.open_in_new_rounded,
                      height: 44,
                      onTap: () => _openOfficialPortal(ctx, alert.officialUrl),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PrimaryCtaButton(
                      label: isBn ? 'মক টেস্ট দিন →' : 'Start Mock →',
                      height: 44,
                      onTap: () {
                        Navigator.pop(ctx);
                        final matchingTest = state.mockTests.firstWhere(
                          (m) => m.examSlug == alert.examSlug && !state.isTestLocked(m),
                          orElse: () => state.mockTests.first,
                        );
                        Navigator.push(
                          context,
                          smoothRoute(LiveTestScreen(test: matchingTest)),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['All', 'Form Out', 'Admit Card', 'Result', 'Upcoming'];
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final isBn = state.language == StudyLanguage.bn;
        final list = state.alerts.where((a) {
          return _filter == 'All' || a.statusBadge == _filter;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(isBn ? 'সরকারি চাকরি বিজ্ঞপ্তি' : 'WB Job Notifications'),
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 12),
                child: LanguageTogglePill(),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: filters.map((f) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // Upcoming WB Exam Calendar Strip
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isBn ? 'আসন্ন WB পরীক্ষার সূচি' : 'Upcoming WB Exam Dates',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: const [
                            Expanded(
                              child: _DateMiniTile(exam: 'Clerkship', date: '01 Mar'),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: _DateMiniTile(exam: 'WBP PET', date: '20 Jan'),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: _DateMiniTile(exam: 'ANM / GNM', date: 'Q2'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              if (list.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          'No alerts in "$_filter" category right now.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => setState(() => _filter = 'All'),
                          child: const Text('Show All Alerts'),
                        ),
                      ],
                    ),
                  ),
                ),

              ...list.map((alert) {
                final title = (isBn && alert.titleBn.isNotEmpty)
                    ? alert.titleBn
                    : alert.title;
                final qual = (isBn && alert.qualificationBn.isNotEmpty)
                    ? alert.qualificationBn
                    : (alert.qualificationEn.isNotEmpty
                        ? alert.qualificationEn
                        : alert.summary);
                final vacText = alert.vacanciesLabel.isNotEmpty
                    ? alert.vacanciesLabel
                    : alert.body;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _StatusBadge(status: alert.statusBadge),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                alert.body,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ),
                            Text(
                              alert.deadlineLabel,
                              style: AppTheme.monoStyle(
                                size: 11.5,
                                color: AppColors.amberFor(context),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _JobMetaBox(
                                label: isBn ? 'যোগ্যতা' : 'Qualification',
                                value: qual,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _JobMetaBox(
                                label: isBn ? 'শূন্যপদ ও পরীক্ষা' : 'Vacancy / Exam',
                                value: '$vacText • ${alert.examDateLabel}',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TonalActionButton(
                                label: isBn ? 'বিস্তারিত তথ্য' : 'Full Notice',
                                icon: Icons.article_outlined,
                                height: 42,
                                onTap: () => _openFullNotificationSheet(
                                  context,
                                  state,
                                  alert,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: PrimaryCtaButton(
                                label: isBn ? 'অফিসিয়াল সাইট' : 'Official Portal',
                                icon: Icons.open_in_new_rounded,
                                height: 42,
                                onTap: () => _openOfficialPortal(
                                  context,
                                  alert.officialUrl,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      'Form Out' => (AppColors.correctTintFor(context), AppColors.correctFor(context)),
      'Admit Card' => (AppColors.saffronTintFor(context), AppColors.amberFor(context)),
      'Result' => (AppColors.wrongTintFor(context), AppColors.wrongFor(context)),
      _ => (AppColors.indigoTintFor(context), AppColors.primaryFor(context)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(
        status,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _JobMetaBox extends StatelessWidget {
  final String label;
  final String value;
  const _JobMetaBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderFor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 10.5),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkFor(context),
                ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderFor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.primaryFor(context),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 3),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _DateMiniTile extends StatelessWidget {
  final String exam;
  final String date;

  const _DateMiniTile({required this.exam, required this.date});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.indigoTintFor(context),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            exam,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryFor(context),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: AppTheme.monoStyle(
              size: 12,
              weight: FontWeight.w700,
              color: AppColors.inkFor(context),
            ),
          ),
        ],
      ),
    );
  }
}
