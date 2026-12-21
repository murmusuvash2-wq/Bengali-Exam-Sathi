import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../../data/mock_wb_data.dart';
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

/// Tactile Primary Gradient CTA with offset depth and sharp leading/trailing affordance.
class PrimaryCtaButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool warmAccent;
  final double height;

  const PrimaryCtaButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.warmAccent = false,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final colors = !enabled
        ? [Colors.grey.shade400, Colors.grey.shade500]
        : warmAccent
            ? const [Color(0xFFD97706), Color(0xFFF59E0B)]
            : const [Color(0xFF1E3A8A), Color(0xFF3355C4)];
    final shadowColor = !enabled
        ? Colors.transparent
        : (warmAccent ? const Color(0xFFD97706) : AppColors.bengalIndigo)
            .withValues(alpha: 0.24);

    return TactileScaleTap(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: shadowColor,
                    offset: const Offset(0, 4),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.1,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Soft-tinted secondary action button (replaces drab grey outline boxes).
class TonalActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final double height;

  const TonalActionButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.foregroundColor,
    this.backgroundColor,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final fg = foregroundColor ?? AppColors.primaryFor(context);
    final bg = backgroundColor ?? AppColors.indigoTintFor(context);
    final enabled = onTap != null;

    return TactileScaleTap(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: fg),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ensures sticky bottom CTA bars always stay above Android 3-button
/// navigation bars and gesture pills even when `padding.bottom == 0` under edge-to-edge.
class SafeBottomBar extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;
  final Border? border;

  const SafeBottomBar({
    super.key,
    required this.child,
    this.backgroundColor,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottomInset = media.viewPadding.bottom > media.padding.bottom
        ? media.viewPadding.bottom
        : media.padding.bottom;
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? Theme.of(context).cardTheme.color,
        border: border ??
            Border(
              top: BorderSide(color: AppColors.borderFor(context)),
            ),
      ),
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: child,
        ),
      ),
    );
  }
}

/// Android edge-to-edge safe modal bottom sheet: clears both gesture pills
/// and Android 3-button navigation bars (`viewPadding.bottom`) as well as the keyboard.
Future<T?> showAppModalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool isDismissible = true,
  bool enableDrag = true,
  bool showDragHandle = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isScrollControlled: isScrollControlled,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    showDragHandle: showDragHandle,
    builder: (ctx) {
      final media = MediaQuery.of(ctx);
      final sysBottom = media.viewPadding.bottom > media.padding.bottom
          ? media.viewPadding.bottom
          : media.padding.bottom;
      final bottomInset =
          media.viewInsets.bottom > sysBottom ? media.viewInsets.bottom : sysBottom;
      return MediaQuery.removePadding(
        context: ctx,
        removeBottom: true,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Builder(builder: builder),
        ),
      );
    },
  );
}

/// Official West Bengal Previous Year Category-Wise Cutoff Archive Sheet.
Future<void> showCutoffArchiveSheet(
  BuildContext context, {
  String? focusExamSlug,
}) async {
  final records = [...MockWbData.historicalCutoffs];
  if (focusExamSlug != null) {
    records.sort((a, b) {
      if (a.examSlug == focusExamSlug && b.examSlug != focusExamSlug) return -1;
      if (b.examSlug == focusExamSlug && a.examSlug != focusExamSlug) return 1;
      return 0;
    });
  }

  await showAppModalSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(ctx).height * 0.82,
      ),
      child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.analytics_outlined,
                    color: AppColors.primaryFor(ctx),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'WB Official Cutoff Archive',
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Text(
                'Category-wise qualifying trends (Gen / OBC / SC / ST)',
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: records.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final r = records[idx];
                    final isFocus = r.examSlug == focusExamSlug;
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isFocus
                            ? AppColors.indigoTintFor(ctx)
                            : Theme.of(ctx).cardTheme.color,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isFocus
                              ? AppColors.primaryFor(ctx)
                              : AppColors.borderFor(ctx),
                          width: isFocus ? 1.4 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  r.examLabel,
                                  style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.saffronTintFor(ctx),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${r.year} • /${r.totalMarks}',
                                  style: AppTheme.monoStyle(
                                    size: 11,
                                    color: AppColors.amberFor(ctx),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _CutoffPill(cat: 'GEN', val: r.genCutoff),
                              _CutoffPill(cat: 'OBC', val: r.obcCutoff),
                              _CutoffPill(cat: 'SC', val: r.scCutoff),
                              _CutoffPill(cat: 'ST', val: r.stCutoff),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            r.note,
                            style: Theme.of(ctx).textTheme.labelMedium,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
  );
}

class _CutoffPill extends StatelessWidget {
  final String cat;
  final String val;

  const _CutoffPill({required this.cat, required this.val});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderFor(context)),
      ),
      child: Text(
        '$cat: $val',
        style: AppTheme.monoStyle(
          size: 11,
          color: AppColors.inkFor(context),
        ),
      ),
    );
  }
}

/// Calm, layout-matched skeleton block respecting reduced-motion settings.
class AppSkeletonBox extends StatefulWidget {
  final double height;
  final double? width;
  final double radius;

  const AppSkeletonBox({
    super.key,
    required this.height,
    this.width,
    this.radius = 10,
  });

  @override
  State<AppSkeletonBox> createState() => _AppSkeletonBoxState();
}

class _AppSkeletonBoxState extends State<AppSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppColors.borderFor(context);
    final disableMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableMotion) {
      return Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: base.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      );
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha = 0.28 + (_controller.value * 0.25);
        return Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            color: base.withValues(alpha: alpha),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        );
      },
    );
  }
}

/// Layout-matched card list placeholder while live content loads.
class AppCardSkeletonList extends StatelessWidget {
  final int count;
  final EdgeInsetsGeometry padding;

  const AppCardSkeletonList({
    super.key,
    this.count = 3,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: padding,
      itemCount: count,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              AppSkeletonBox(height: 14, width: 110, radius: 7),
              SizedBox(height: 10),
              AppSkeletonBox(height: 18, radius: 8),
              SizedBox(height: 8),
              AppSkeletonBox(height: 14, width: 210, radius: 7),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the hosted Privacy Policy & Terms page, with an offline fallback dialog.
Future<void> openPrivacyPolicy(BuildContext context) async {
  final uri = Uri.parse(AppConfig.privacyPolicyUrl);
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      return;
    }
  } catch (_) {}
  if (!context.mounted) return;
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Privacy Policy & Terms'),
      content: const SingleChildScrollView(
        child: Text(
          'Bengali Exam Sathi stores only your profile details (name, email, district, '
          'target exam) and mock test progress on Supabase (ap-south-1) to sync across '
          'devices and power the WB rank list. Guest progress stays local on your device. '
          'We never sell your data. You can delete your account anytime from Settings.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
