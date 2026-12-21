import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../ai_sathi/ai_sathi_screen.dart';
import '../shared/widgets.dart';
import '../tests/revision_hub_screen.dart';

class ProfileLeaderboardScreen extends StatefulWidget {
  /// 0 = Weekly Report Card, 1 = Leaderboard, 2 = My Profile
  final int initialTab;

  const ProfileLeaderboardScreen({super.key, this.initialTab = 0});

  @override
  State<ProfileLeaderboardScreen> createState() => _ProfileLeaderboardScreenState();
}

class _ProfileLeaderboardScreenState extends State<ProfileLeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _leaderboardExamFilter = 'all';
  List<LeaderboardEntry> _leaderboard = [];
  bool _loadingLeaderboard = true;

  late final TextEditingController _nameController;
  late String _draftDistrict;
  late String _draftExamSlug;
  late int _draftGoal;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 2),
    );
    final state = AppState.instance;
    _nameController = TextEditingController(text: state.userName);
    _draftDistrict = kWbDistricts.contains(state.userDistrict)
        ? state.userDistrict
        : 'Kolkata';
    _draftExamSlug = state.selectedExamSlug;
    _draftGoal = state.dailyGoal;
    _loadLeaderboard();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadLeaderboard() async {
    setState(() => _loadingLeaderboard = true);
    final list = await AppState.instance.fetchLeaderboard(
      examSlug: _leaderboardExamFilter,
    );
    if (!mounted) return;
    setState(() {
      _leaderboard = list;
      _loadingLeaderboard = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(state.tr('রিপোর্ট ও র‍্যাংক', 'Rank & Profile')),
            actions: [
              IconButton(
                tooltip: 'Share Weekly Report',
                icon: const Icon(Icons.share_outlined),
                onPressed: () async {
                  final text =
                      'Bengali Exam Sathi — Weekly Report Card\n'
                      '${state.userName} (${state.userDistrict})\n'
                      'Grade: ${state.weeklyGrade} | XP: ${state.totalXp} | Streak: ${state.streakDays}d\n'
                      'Weekly Solved: ${state.weeklySolvedTotal} Qs | Accuracy: ${state.weeklyAccuracyPercent.toStringAsFixed(0)}%';
                  await Clipboard.setData(ClipboardData(text: text));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Weekly Report Card copied! বন্ধুদের সাথে শেয়ার করুন।'),
                      ),
                    );
                  }
                },
              ),
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child: LanguageTogglePill(),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                Tab(text: state.tr('সাপ্তাহিক রিপোর্ট', 'Weekly Report')),
                Tab(text: state.tr('লিডারবোর্ড', 'Leaderboard')),
                Tab(text: state.tr('প্রোফাইল', 'My Profile')),
              ],
            ),
          ),
          body: SafeArea(
            top: false,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildWeeklyReportTab(context, state),
                _buildLeaderboardTab(context, state),
                _buildProfileTab(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWeeklyReportTab(BuildContext context, AppState state) {
    final dailyStats = state.weeklyDailyStats;
    final maxVal = dailyStats.fold<int>(
      state.dailyGoal,
      (prev, s) => s.solvedCount > prev ? s.solvedCount : prev,
    );
    final mastery = state.subjectMasteryMap.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final weakSubject = mastery.isNotEmpty ? mastery.first.key : 'Arithmetic';

    return RefreshIndicator(
      onRefresh: () async => _loadLeaderboard(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Weekly Grade Hero Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.bengalIndigo,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white30),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    state.weeklyGrade,
                    style: AppTheme.monoStyle(
                      size: 26,
                      weight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.tr('সাপ্তাহিক রিপোর্ট কার্ড', 'WEEKLY REPORT CARD'),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${state.userName} • ${state.userDistrict}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${state.totalXp} XP • ${state.streakDays} Day Streak • ${state.activePreset.titleEn}',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 4 Report KPI Tiles (safe under >= 1.3x font scaling)
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 100,
            ),
            children: [
              _ReportStatTile(
                label: state.tr('এই সপ্তাহে সল্ভড', 'Solved This Week'),
                value: '${state.weeklySolvedTotal} Qs',
                color: AppColors.primaryFor(context),
                bg: AppColors.indigoTintFor(context),
              ),
              _ReportStatTile(
                label: state.tr('সাপ্তাহিক একুরেসি', 'Weekly Accuracy'),
                value: '${state.weeklyAccuracyPercent.toStringAsFixed(0)}%',
                color: AppColors.correctFor(context),
                bg: AppColors.correctTintFor(context),
              ),
              _ReportStatTile(
                label: state.tr('মক টেস্ট সম্পন্ন', 'Mocks Completed'),
                value: '${state.totalMocksCompleted} Tests',
                color: AppColors.amberFor(context),
                bg: AppColors.saffronTintFor(context),
              ),
              _ReportStatTile(
                label: state.tr('দৈনিক টার্গেট', 'Daily Goal'),
                value: '${state.dailyAnswered}/${state.dailyGoal} Qs',
                color: AppColors.inkFor(context),
                bg: Theme.of(context).cardTheme.color ?? AppColors.scholarCanvas,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 7-Day Activity Bar Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        state.tr('৭ দিনের অনুশীলন', '7-Day Study Activity'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${state.tr('লক্ষ্য', 'Goal')}: ${state.dailyGoal} Qs/day',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 132,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: dailyStats.map((day) {
                        final ratio = maxVal == 0
                            ? 0.0
                            : (day.solvedCount / maxVal).clamp(0.08, 1.0);
                        final metGoal = day.solvedCount >= day.goalCount;
                        return Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${day.solvedCount}',
                                style: AppTheme.monoStyle(
                                  size: 10.5,
                                  color: AppColors.mutedFor(context),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Flexible(
                                child: FractionallySizedBox(
                                  heightFactor: ratio,
                                  widthFactor: 0.56,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: metGoal
                                          ? AppColors.correctFor(context)
                                          : AppColors.primaryFor(context),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                day.dayLabel,
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Subject Mastery & Focus Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Subject Mastery & Weekly Focus',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  ...mastery.map((entry) {
                    final pct = entry.value.clamp(0, 100).toDouble();
                    final isStrong = pct >= 75;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  entry.key,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              Text(
                                '${pct.toStringAsFixed(0)}%',
                                style: AppTheme.monoStyle(
                                  size: 12.5,
                                  color: isStrong
                                      ? AppColors.correctFor(context)
                                      : AppColors.amberFor(context),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: pct / 100,
                              minHeight: 7,
                              backgroundColor: AppColors.borderFor(context),
                              color: isStrong
                                  ? AppColors.correctFor(context)
                                  : AppColors.amberFor(context),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.saffronTintFor(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.trending_up_rounded,
                          color: AppColors.amberFor(context),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Focus Next: $weakSubject প্রশ্ন বেশি করে রিভিশন দিন।',
                            style: TextStyle(
                              color: AppColors.inkFor(context),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              smoothRoute(const RevisionHubScreen()),
                            );
                          },
                          child: const Text('Revise'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Speed, Topic & Accuracy Coach Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.speed_rounded, color: AppColors.primaryFor(context)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.tr(
                            'টপিক স্পিড ও একুরেসি কোচ',
                            'Speed, Topic & Accuracy Coach',
                          ),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (!state.hasLiveTopicStats)
                    Text(
                      state.tr(
                        'প্রথম মক বা প্র্যাকটিস টেস্ট সাবমিট করলেই এখানে আপনার সবচেয়ে দ্রুত, ধীর (slow) ও দুর্বল টপিক দেখাবে।',
                        'Submit any mock or practice test to unlock per-topic speed (sec/Q), impulsive wrong-answer traps, and custom AI study plans.',
                      ),
                      style: Theme.of(context).textTheme.bodyMedium,
                    )
                  else ...[
                    if (state.weakestTopics.isNotEmpty)
                      _CoachDiagRow(
                        label: 'Weakest Topic',
                        value:
                            '${state.weakestTopics.first.topic} (${state.weakestTopics.first.accuracyPercent.toStringAsFixed(0)}% Acc)',
                        color: AppColors.wrongFor(context),
                      ),
                    if (state.slowestTopics.isNotEmpty)
                      _CoachDiagRow(
                        label: 'Slowest Zone',
                        value:
                            '${state.slowestTopics.first.topic} (${state.slowestTopics.first.avgSecondsPerQ.toStringAsFixed(0)}s/Q)',
                        color: AppColors.amberFor(context),
                      ),
                    if (state.fastestTopics.isNotEmpty)
                      _CoachDiagRow(
                        label: 'Fastest Strong Zone',
                        value:
                            '${state.fastestTopics.first.topic} (${state.fastestTopics.first.avgSecondsPerQ.toStringAsFixed(0)}s/Q)',
                        color: AppColors.correctFor(context),
                      ),
                  ],
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          smoothRoute(
                            AiSathiScreen(
                              initialMode: 'study_plan',
                              initialPrompt:
                                  'Analyze my weak subjects, weak topics, fastest vs slowest topics, and build my 7-day study & accuracy improvement plan for ${state.activePreset.titleEn}.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.auto_awesome, size: 18),
                      label: Text(
                        state.tr(
                          'AI স্টাডি প্ল্যান ও পরামর্শ নিন →',
                          'Build My AI Study Plan →',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardTab(BuildContext context, AppState state) {
    final filters = [
      ('all', 'All WB'),
      ('wbcs-prelims', 'WBCS'),
      ('wbp-constable', 'WBP'),
      ('wbpsc-food-si', 'Food SI'),
      ('wb-primary-tet', 'TET'),
      ('wbpsc-clerkship', 'Clerkship'),
      ('anm-gnm', 'ANM & GNM'),
    ];

    final currentRankEntry = _leaderboard.firstWhere(
      (e) => e.isCurrentUser,
      orElse: () => LeaderboardEntry(
        rank: _leaderboard.length + 1,
        name: '${state.userName} (You)',
        district: state.userDistrict,
        examSlug: state.selectedExamSlug,
        totalXp: state.totalXp,
        streakDays: state.streakDays,
        accuracyPercent: state.weeklyAccuracyPercent,
        testsTaken: state.attemptHistory.length,
        isCurrentUser: true,
      ),
    );

    return RefreshIndicator(
      onRefresh: _loadLeaderboard,
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: filters.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(item.$2),
                    selected: _leaderboardExamFilter == item.$1,
                    onSelected: (_) {
                      setState(() => _leaderboardExamFilter = item.$1);
                      _loadLeaderboard();
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // Current User Rank Banner
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.indigoTintFor(context),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.bengalIndigo,
                    child: Text(
                      '#${currentRankEntry.rank}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your All-Bengal Rank: #${currentRankEntry.rank}',
                          style: TextStyle(
                            color: AppColors.primaryFor(context),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${state.userDistrict} • ${state.totalXp} XP • ${state.streakDays}d streak',
                          style: TextStyle(
                            color: AppColors.inkFor(context),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: _loadingLeaderboard
                ? const AppCardSkeletonList(
                    count: 5,
                    padding: EdgeInsets.fromLTRB(16, 4, 16, 20),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: _leaderboard.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final entry = _leaderboard[i];
                      final isTop3 = entry.rank <= 3;
                      final medalColor = entry.rank == 1
                          ? const Color(0xFFD97706)
                          : entry.rank == 2
                              ? const Color(0xFF64748B)
                              : entry.rank == 3
                                  ? const Color(0xFFB45309)
                                  : AppColors.indigoSoftTint;

                      return Card(
                        color: entry.isCurrentUser
                            ? AppColors.indigoTintFor(context)
                            : null,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: isTop3
                                ? medalColor
                                : AppColors.indigoTintFor(context),
                            child: Text(
                              '${entry.rank}',
                              style: TextStyle(
                                color: isTop3
                                    ? Colors.white
                                    : AppColors.primaryFor(context),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          title: Text(
                            entry.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: entry.isCurrentUser
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: entry.isCurrentUser
                                  ? AppColors.primaryFor(context)
                                  : AppColors.inkFor(context),
                            ),
                          ),
                          subtitle: Text(
                            '${entry.district} • ${entry.accuracyPercent.toStringAsFixed(0)}% Acc • ${entry.streakDays}d',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${entry.totalXp} XP',
                                style: AppTheme.monoStyle(
                                  size: 13.5,
                                  weight: FontWeight.w800,
                                  color: AppColors.primaryFor(context),
                                ),
                              ),
                              Text(
                                '${entry.testsTaken} mocks',
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab(BuildContext context, AppState state) {
    final initials = state.userName
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.bengalIndigo,
                  child: Text(
                    initials.isEmpty ? 'WB' : initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.userName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${state.userDistrict} • ${state.isGuest ? 'Guest Mode' : 'Synced Aspirant'}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (state.isGuest) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.indigoTintFor(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderFor(context)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.cloud_upload_outlined,
                  color: AppColors.primaryFor(context),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    state.tr(
                      'XP ও র‍্যাংক ক্লাউডে সেভ রাখতে Google বা Email দিয়ে লগইন করুন।',
                      'Connect Google or Email to save your XP, streaks & All-Bengal rank.',
                    ),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.inkFor(context),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => state.signOut(),
                  child: Text(state.tr('লগইন', 'Connect')),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.tr('প্রোফাইল সম্পাদনা করুন', 'Edit Aspirant Profile'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: state.tr('আপনার নাম', 'Full Name'),
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _draftDistrict,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: state.tr('পশ্চিমবঙ্গের জেলা', 'West Bengal District'),
                    prefixIcon: const Icon(Icons.location_on_outlined),
                  ),
                  items: kWbDistricts
                      .map((d) => DropdownMenuItem(
                            value: d,
                            child: Text(d, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _draftDistrict = v);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _draftExamSlug,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: state.tr('প্রধান লক্ষ্য পরীক্ষা', 'Primary Target Exam'),
                    prefixIcon: const Icon(Icons.flag_outlined),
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
                    if (v != null) setState(() => _draftExamSlug = v);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: [10, 20, 30, 50].contains(_draftGoal)
                      ? _draftGoal
                      : 20,
                  decoration: InputDecoration(
                    labelText: state.tr('দৈনিক প্রশ্নের লক্ষ্য', 'Daily Question Goal'),
                    prefixIcon: const Icon(Icons.track_changes_rounded),
                  ),
                  items: const [
                    DropdownMenuItem(value: 10, child: Text('10 Questions / day')),
                    DropdownMenuItem(value: 20, child: Text('20 Questions / day')),
                    DropdownMenuItem(value: 30, child: Text('30 Questions / day')),
                    DropdownMenuItem(value: 50, child: Text('50 Questions / day')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _draftGoal = v);
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await state.updateUserProfile(
                        name: _nameController.text,
                        district: _draftDistrict,
                        targetExamSlug: _draftExamSlug,
                        dailyGoal: _draftGoal,
                      );
                      await _loadLeaderboard();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('প্রোফাইল ও লিডারবোর্ড সেভ হয়েছে!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.save_outlined),
                    label: Text(state.tr('প্রোফাইল সেভ করুন', 'Save Profile')),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: Text(state.tr('ডার্ক মোড (নাইট স্টাডি)', 'Dark Mode (Night Study)')),
            value: state.darkMode,
            onChanged: state.setDarkMode,
          ),
        ),
      ],
    );
  }
}

class _ReportStatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;

  const _ReportStatTile({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.mutedFor(context),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.monoStyle(
              size: 17,
              weight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _CoachDiagRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _CoachDiagRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: color,
                    fontSize: 13,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
