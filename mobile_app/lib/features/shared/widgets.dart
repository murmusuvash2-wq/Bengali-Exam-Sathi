import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

/// Real-exam style segmented switch: switches cleanly between বাংলা and EN.
class LanguageTogglePill extends StatelessWidget {
  const LanguageTogglePill({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final isEn = state.language == StudyLanguage.en;
        return Semantics(
          button: true,
          label: isEn ? 'Switch language to Bengali' : 'Switch language to English',
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              state.toggleBnEn();
            },
            borderRadius: BorderRadius.circular(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Center(
                widthFactor: 1.0,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.scholarCanvas,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.borderFor(context),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _SegSegment(label: 'বাং', active: !isEn),
                      _SegSegment(label: 'EN', active: isEn),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SegSegment extends StatelessWidget {
  final String label;
  final bool active;

  const _SegSegment({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedContainer(
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: active ? AppColors.bengalIndigo : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.25,
              color: active ? Colors.white : AppColors.mutedFor(context),
            ),
      ),
    );
  }
}

class BilingualQuestionText extends StatelessWidget {
  final String bn;
  final String en;
  final StudyLanguage language;
  final TextStyle? bnStyle;
  final TextStyle? enStyle;
  final double? fontScale;

  const BilingualQuestionText({
    super.key,
    required this.bn,
    required this.en,
    required this.language,
    this.bnStyle,
    this.enStyle,
    this.fontScale,
  });

  @override
  Widget build(BuildContext context) {
    final scale = fontScale ?? AppState.instance.questionFontScale;
    final defaultBn = bnStyle ??
        Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 16.5 * scale,
              height: 1.55,
            );
    final defaultEn = enStyle ??
        Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 15 * scale,
              height: 1.5,
            );

    if (language == StudyLanguage.en) {
      return Text(en, style: defaultBn);
    }
    if (language == StudyLanguage.both) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(bn, style: defaultBn),
          const SizedBox(height: 8),
          Text(en, style: defaultEn),
        ],
      );
    }
    // Default clean Bengali-only exam display
    return Text(bn, style: defaultBn);
  }
}

/// Tactile press-scale card wrapper (0.96 scale over 150ms ease-out + light haptic)
class TactileScaleTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  const TactileScaleTap({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
  });

  @override
  State<TactileScaleTap> createState() => _TactileScaleTapState();
}

class _TactileScaleTapState extends State<TactileScaleTap> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      button: widget.onTap != null,
      child: GestureDetector(
        onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
        onTapUp: widget.onTap == null
            ? null
            : (_) {
                setState(() => _pressed = false);
                HapticFeedback.lightImpact();
                widget.onTap?.call();
              },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: (_pressed && !reduceMotion) ? 0.96 : 1.0,
          duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Smooth ease-out slide + fade route transition (respects reduced motion)
Route<T> smoothRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 240),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (context, animation, _, child) {
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        return FadeTransition(opacity: animation, child: child);
      }
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.03, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
