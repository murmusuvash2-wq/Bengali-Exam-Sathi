import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../core/services/focus_reminder_service.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../shared/widgets.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onReady;

  const SplashScreen({super.key, required this.onReady});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String _version = 'v1.0.0';
  bool _entered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _entered = true);
    });
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    String detectedVersion = _version;
    await Future.wait([
      PackageInfo.fromPlatform().then((info) {
        detectedVersion = 'v${info.version}';
      }).catchError((_) {}),
      AppState.instance.init(),
      FocusReminderService.instance.init(),
      Future<void>.delayed(const Duration(milliseconds: 350)),
    ]);
    if (!mounted) return;
    setState(() => _version = detectedVersion);
    widget.onReady();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Scaffold(
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 3),
                AnimatedOpacity(
                  opacity: _entered ? 1 : 0,
                  duration: Duration(milliseconds: reduceMotion ? 0 : 350),
                  curve: Curves.easeOutCubic,
                  child: AnimatedScale(
                    scale: (_entered || reduceMotion) ? 1.0 : 0.96,
                    duration: Duration(milliseconds: reduceMotion ? 0 : 350),
                    curve: Curves.easeOutCubic,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const BrandLogoIcon(size: 88, radius: 22),
                        const SizedBox(height: 22),
                        Text(
                          'Bengali Exam Sathi',
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'সরকারি চাকরির বিশ্বস্ত সাথী',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppColors.mutedFor(context),
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(flex: 3),
                SizedBox(
                  width: 150,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: const LinearProgressIndicator(minHeight: 4),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'West Bengal Govt Exams • WBCS • WBP • TET',
                  style: Theme.of(context).textTheme.labelMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  _version,
                  style: AppTheme.monoStyle(
                    size: 12,
                    color: AppColors.mutedFor(context),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
