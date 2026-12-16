import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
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

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() => _version = 'v${info.version}');
      }
    } catch (_) {}

    await AppState.instance.init();
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (mounted) {
      widget.onReady();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            children: [
              const Spacer(flex: 3),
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
                      color: AppColors.slateMuted,
                    ),
                textAlign: TextAlign.center,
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
                  color: AppColors.slateMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
