import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';

class WbAlertsScreen extends StatefulWidget {
  const WbAlertsScreen({super.key});

  @override
  State<WbAlertsScreen> createState() => _WbAlertsScreenState();
}

class _WbAlertsScreenState extends State<WbAlertsScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final filters = ['All', 'Form Out', 'Admit Card', 'Upcoming'];
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final list = state.alerts.where((a) {
          return _filter == 'All' || a.statusBadge == _filter;
        }).toList();

        return Scaffold(
      appBar: AppBar(title: const Text('WB Exam Alerts')),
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

          // Upcoming WB Exam Calendar Strip (3 clean columns, no clipping)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Upcoming WB Exam Dates',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: const [
                        Expanded(
                          child: _DateMiniTile(
                            exam: 'WBCS Prelims',
                            date: '21 Jun',
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: _DateMiniTile(
                            exam: 'WBP PET',
                            date: '05 Jul',
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: _DateMiniTile(
                            exam: 'Food SI',
                            date: '18 Jul',
                          ),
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
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.indigoTintFor(context),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            alert.statusBadge,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(color: AppColors.primaryFor(context)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            alert.body,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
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
                      alert.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      alert.summary,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final uri = Uri.tryParse(alert.officialUrl);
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
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        },
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: const Text('Official Portal Notice'),
                      ),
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
