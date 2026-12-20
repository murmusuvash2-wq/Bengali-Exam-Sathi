import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';
import '../shared/widgets.dart';

/// Post-login onboarding step: collects Name, WB District, Target Exam,
/// Preferred Language, and Daily Goal before entering Homepage (_MainShell).
class ProfileSetupScreen extends StatefulWidget {
  final VoidCallback onCompleted;

  const ProfileSetupScreen({super.key, required this.onCompleted});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  late final TextEditingController _nameController;
  late String _district;
  late String _examSlug;
  late StudyLanguage _language;
  late int _dailyGoal;
  bool _saving = false;

  static const List<int> _goalPresets = [10, 20, 30, 50];

  @override
  void initState() {
    super.initState();
    final state = AppState.instance;
    final initialName = state.userName == 'WB Aspirant' ? '' : state.userName;
    _nameController = TextEditingController(text: initialName);
    _district = kWbDistricts.contains(state.userDistrict)
        ? state.userDistrict
        : 'Kolkata';
    _examSlug = state.exams.any((e) => e.slug == state.selectedExamSlug)
        ? state.selectedExamSlug
        : (state.exams.isNotEmpty ? state.exams.first.slug : 'wbcs-prelims');
    _language = state.language == StudyLanguage.en
        ? StudyLanguage.en
        : StudyLanguage.bn;
    _dailyGoal = _goalPresets.contains(state.dailyGoal) ? state.dailyGoal : 20;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveAndContinue() async {
    final name = _nameController.text.trim();
    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _language == StudyLanguage.en
                ? 'Please enter your name (at least 2 characters).'
                : 'অনুগ্রহ করে আপনার নাম লিখুন (কমপক্ষে ২ অক্ষর)।',
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    await AppState.instance.updateUserProfile(
      name: name,
      district: _district,
      targetExamSlug: _examSlug,
      dailyGoal: _dailyGoal,
      language: _language,
      markCompleted: true,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final isEn = _language == StudyLanguage.en;
    final email = state.currentUserEmail;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const BrandLogoIcon(size: 32, radius: 9),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isEn ? 'Complete Your Profile' : 'প্রোফাইল সেটআপ করুন',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _saving ? null : () => state.signOut(),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: Text(isEn ? 'Switch' : 'লগআউট'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.indigoTintFor(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderFor(context)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.bengalIndigo,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEn
                              ? 'Personalize your WB Exam Dashboard'
                              : 'আপনার পরীক্ষার ড্যাশবোর্ড সাজান',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          email ??
                              (isEn
                                  ? 'Pick your target exam & district for state ranking'
                                  : 'টার্গেট পরীক্ষা ও জেলা বেছে নিন'),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isEn ? 'Full Name' : 'আপনার নাম',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: isEn
                            ? 'Enter your full name'
                            : 'যেমন: অনির্বাণ সেন',
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),

                    Text(
                      isEn ? 'West Bengal District' : 'পশ্চিমবঙ্গের জেলা',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _district,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      items: kWbDistricts
                          .map(
                            (d) => DropdownMenuItem(
                              value: d,
                              child: Text(d, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _district = v);
                      },
                    ),
                    const SizedBox(height: 14),

                    Text(
                      isEn ? 'Primary Target Exam' : 'প্রধান লক্ষ্য পরীক্ষা',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _examSlug,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      items: state.exams
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.slug,
                              child: Text(
                                isEn ? e.titleEn : e.titleBn,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _examSlug = v);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isEn ? 'Preferred Medium' : 'প্রশ্নের ভাষা',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('বাংলা (Bengali)')),
                            selected: _language == StudyLanguage.bn,
                            onSelected: (_) =>
                                setState(() => _language = StudyLanguage.bn),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('English')),
                            selected: _language == StudyLanguage.en,
                            onSelected: (_) =>
                                setState(() => _language = StudyLanguage.en),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isEn ? 'Daily Practice Goal' : 'দৈনিক অনুশীলন লক্ষ্য',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _goalPresets.map((g) {
                        return ChoiceChip(
                          label: Text('$g Qs / day'),
                          selected: _dailyGoal == g,
                          onSelected: (_) => setState(() => _dailyGoal = g),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeBottomBar(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _saveAndContinue,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      isEn
                          ? 'Save Profile & Go to Home →'
                          : 'প্রোফাইল সেভ করে হোমে যান →',
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
