import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/mock_wb_data.dart';
import '../../data/models/exam_models.dart';
import '../shared/widgets.dart';

/// Chapter-Wise Math Shortcut Formulas & Most Repeated High-Yield GK Pattern Vault.
class PatternNotesScreen extends StatefulWidget {
  /// 0 = Math Shortcuts, 1 = Repeated GK & Pattern
  final int initialTab;
  final String? initialGkCategory;

  const PatternNotesScreen({
    super.key,
    this.initialTab = 0,
    this.initialGkCategory,
  });

  @override
  State<PatternNotesScreen> createState() => _PatternNotesScreenState();
}

class _PatternNotesScreenState extends State<PatternNotesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedGkCategory = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    if (widget.initialGkCategory != null) {
      _selectedGkCategory = widget.initialGkCategory!;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final isEn = state.language == StudyLanguage.en;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.tr('গণিত শর্টকাট ও জিকে', 'Math Shortcuts & WB GK'),
            ),
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 12),
                child: LanguageTogglePill(),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              tabs: [
                Tab(text: state.tr('অঙ্কের শর্টকাট', 'Math Formulas')),
                Tab(text: state.tr('গুরুত্বপূর্ণ জিকে', 'High-Yield GK')),
              ],
            ),
          ),
          body: SafeArea(
            top: false,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMathTab(),
                _buildGkTab(isEn),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMathTab() {
    final chapters = MockWbData.mathChapters;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: chapters.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.indigoTintFor(context),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'WBPSC Food SI, Clerkship, WBP Constable ও WBCS অঙ্কের জন্য অধ্যায়ভিত্তিক শর্টকাট সূত্র ও পরীক্ষার গুরুত্বপূর্ণ উদাহরণ:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primaryFor(context),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          );
        }
        final ch = chapters[i - 1];
        return Card(
          child: ExpansionTile(
            initiallyExpanded: i == 1,
            tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            leading: CircleAvatar(
              backgroundColor: AppColors.saffronTintFor(context),
              child: Text(
                '$i',
                style: TextStyle(
                  color: AppColors.amberFor(context),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            title: Text(
              ch.chapterTitleBn,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Text(
              ch.chapterTitleEn,
              style: Theme.of(context).textTheme.labelMedium,
            ),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Exam Focus: ${ch.examPatternNote}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.inkFor(context),
                      ),
                ),
              ),
              const SizedBox(height: 10),
              ...ch.shortcuts.map(
                (rule) => Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        size: 18,
                        color: AppColors.amberFor(context),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          rule,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.inkFor(context),
                                height: 1.45,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.correctTintFor(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  ch.repeatedExample,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.correctFor(context),
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGkTab(bool isEn) {
    final categories = [
      'All',
      'Exam Focus',
      'Rivers',
      'National Parks',
      'Festivals',
    ];

    final topics = MockWbData.staticGkTopics.where((t) {
      if (_selectedGkCategory == 'All') return true;
      return t.category == _selectedGkCategory;
    }).toList();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(
            children: categories.map((cat) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: _selectedGkCategory == cat,
                  onSelected: (_) => setState(() => _selectedGkCategory = cat),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            itemCount: topics.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final topic = topics[i];
              final points = isEn ? topic.pointsEn : topic.pointsBn;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.indigoTintFor(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          topic.category,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: AppColors.primaryFor(context),
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isEn ? topic.titleEn : topic.titleBn,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Divider(height: 20),
                      ...points.map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: Text(
                            p,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  fontSize: 15,
                                  height: 1.5,
                                ),
                          ),
                        ),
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
}
