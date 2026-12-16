import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/models/exam_models.dart';

class BrandLogoIcon extends StatelessWidget {
  final double size;
  final double radius;

  const BrandLogoIcon({super.key, this.size = 56, this.radius = 16});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        'assets/brand/app_logo.jpg',
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}

class LanguageTogglePill extends StatelessWidget {
  const LanguageTogglePill({super.key});

  String _label(StudyLanguage lang) {
    switch (lang) {
      case StudyLanguage.bn:
        return 'বাং';
      case StudyLanguage.en:
        return 'EN';
      case StudyLanguage.both:
        return 'বাং | EN';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return InkWell(
          onTap: state.cycleLanguage,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.purePaper,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.whisperHairline,
              ),
            ),
            child: Text(
              _label(state.language),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isDark ? AppColors.darkInk : AppColors.bengalIndigo,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        );
      },
    );
  }
}

class BilingualQuestionText extends StatelessWidget {
  final String bn;
  final String en;
  final StudyLanguage language;
  final TextStyle? bnStyle;
  final TextStyle? enStyle;

  const BilingualQuestionText({
    super.key,
    required this.bn,
    required this.en,
    required this.language,
    this.bnStyle,
    this.enStyle,
  });

  @override
  Widget build(BuildContext context) {
    final defaultBn = bnStyle ??
        Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 16.5,
              height: 1.5,
            );
    final defaultEn = enStyle ??
        Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 14.5,
              height: 1.45,
            );

    if (language == StudyLanguage.bn) {
      return Text(bn, style: defaultBn);
    }
    if (language == StudyLanguage.en) {
      return Text(en, style: defaultBn);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(bn, style: defaultBn),
        const SizedBox(height: 8),
        Text(en, style: defaultEn),
      ],
    );
  }
}
