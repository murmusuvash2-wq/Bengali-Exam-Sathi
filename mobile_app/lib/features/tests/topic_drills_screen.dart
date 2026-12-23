import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../shared/widgets.dart';
import 'live_test_screen.dart';

/// Chapter & Topic-Wise Practice Drills for the selected West Bengal exam.
class TopicDrillsScreen extends StatefulWidget {
  final String? initialExamSlug;

  const TopicDrillsScreen({super.key, this.initialExamSlug});

  @override
  State<TopicDrillsScreen> createState() => _TopicDrillsScreenState();
}

class _TopicDrillsScreenState extends State<TopicDrillsScreen> {
  late String _examSlug;
  String _selectedSection = 'All';
  String _searchQuery = '';
  bool _practiceMode = true;
  bool _loading = true;
  List<TopicDrillBucket> _topics = const [];

  @override
  void initState() {
    super.initState();
    _examSlug = widget.initialExamSlug ?? AppState.instance.selectedExamSlug;
    _loadTopics();
  }

  Future<void> _loadTopics() async {
    if (!_loading && mounted) {
      setState(() => _loading = true);
    }
    final items = await AppState.instance.fetchTopicsForExam(_examSlug);
    if (!mounted) return;
    setState(() {
      _topics = items;
      _selectedSection = 'All';
      _loading = false;
    });
  }

  void _startDrill(TopicDrillBucket bucket) {
    final drillTest = AppState.instance.createTopicDrillMock(
      examSlug: bucket.examSlug,
      sectionName: bucket.sectionName,
      topic: bucket.topic,
      questionCount: bucket.questionCount.clamp(5, 15),
    );
    Navigator.push(
      context,
      smoothRoute(
        LiveTestScreen(
          test: drillTest,
          isPracticeMode: _practiceMode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final sections = <String>{
          'All',
          ..._topics.map((t) => t.sectionName),
        }.toList();

        final q = _searchQuery.trim().toLowerCase();
        final filtered = _topics.where((t) {
          final secOk =
              _selectedSection == 'All' || t.sectionName == _selectedSection;
          final queryOk = q.isEmpty ||
              t.topic.toLowerCase().contains(q) ||
              t.sectionName.toLowerCase().contains(q);
          return secOk && queryOk;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(state.tr('টপিক ভিত্তিক প্র্যাকটিস', 'Topic Drills')),
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 12),
                child: LanguageTogglePill(),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: state.exams.any((e) => e.slug == _examSlug)
                                ? _examSlug
                                : state.exams.first.slug,
                            isExpanded: true,
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: state.tr('পরীক্ষা', 'Target Exam'),
                            ),
                            items: state.exams
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e.slug,
                                    child: Text(
                                      state.tr(e.titleBn, e.titleEn),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (slug) {
                              if (slug != null && slug != _examSlug) {
                                setState(() => _examSlug = slug);
                                _loadTopics();
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        ChoiceChip(
                          label: Text(
                            _practiceMode
                                ? state.tr('প্র্যাকটিস মোড', 'Practice')
                                : state.tr('টাইমার মোড', 'Timed'),
                          ),
                          selected: _practiceMode,
                          onSelected: (v) => setState(() => _practiceMode = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      decoration: InputDecoration(
                        isDense: true,
                        prefixIcon: const Icon(Icons.search_rounded),
                        hintText: state.tr(
                          'অধ্যায় বা টপিক খুঁজুন (যেমন: Profit, Rivers)...',
                          'Search chapter or topic (e.g. Profit, Rivers)...',
                        ),
                      ),
                      onChanged: (v) => setState(() => _searchQuery = v),
                    ),
                  ],
                ),
              ),
              if (sections.length > 1)
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: sections.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final sec = sections[i];
                      return ChoiceChip(
                        label: Text(sec),
                        selected: _selectedSection == sec,
                        onSelected: (_) =>
                            setState(() => _selectedSection = sec),
                      );
                    },
                  ),
                ),
              Expanded(
                child: _loading
                    ? const AppCardSkeletonList(count: 5)
                    : filtered.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                state.tr(
                                  'কোনো টপিক পাওয়া যায়নি। অন্য বিষয় বেছে নিন।',
                                  'No topics match this filter.',
                                ),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (_, i) {
                              final item = filtered[i];
                              return Card(
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        AppColors.indigoTintFor(context),
                                    child: Icon(
                                      Icons.menu_book_rounded,
                                      size: 20,
                                      color: AppColors.primaryFor(context),
                                    ),
                                  ),
                                  title: Text(
                                    item.topic,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  subtitle: Text(
                                    '${item.sectionName} • ${item.questionCount} Qs',
                                    style:
                                        Theme.of(context).textTheme.labelMedium,
                                  ),
                                  trailing: PrimaryCtaButton(
                                    label: state.tr('শুরু', 'Drill'),
                                    height: 36,
                                    onTap: () => _startDrill(item),
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}
