import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/theme.dart';
import '../shared/widgets.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onAuthenticated;

  const LoginScreen({super.key, required this.onAuthenticated});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _awaitingOtp = false;
  bool _loading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handlePhoneSubmit() async {
    final phone = _phoneController.text.trim();
    if (phone.length < 10) {
      _showSnack('Please enter a valid 10-digit mobile number.');
      return;
    }
    setState(() => _loading = true);
    if (!_awaitingOtp) {
      final err = await AppState.instance.sendPhoneOtp(phone);
      setState(() => _loading = false);
      if (err != null) {
        _showSnack(err);
        return;
      }
      if (AppState.instance.isLoggedIn) {
        widget.onAuthenticated();
      } else {
        setState(() => _awaitingOtp = true);
      }
    } else {
      final err = await AppState.instance.verifyPhoneOtp(
        phone,
        _otpController.text.trim(),
      );
      setState(() => _loading = false);
      if (err != null) {
        _showSnack(err);
      } else {
        widget.onAuthenticated();
      }
    }
  }

  Future<void> _handleGoogle() async {
    setState(() => _loading = true);
    final err = await AppState.instance.signInWithGoogle();
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      _showSnack(err);
    } else if (AppState.instance.isLoggedIn) {
      widget.onAuthenticated();
    }
  }

  Future<void> _handleGuest() async {
    await AppState.instance.enterAsGuest();
    if (mounted) widget.onAuthenticated();
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerRight,
                child: LanguageTogglePill(),
              ),
              const SizedBox(height: 36),
              const BrandLogoIcon(size: 64, radius: 16),
              const SizedBox(height: 16),
              Text(
                'Bengali Exam Sathi',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'WBCS • WBP • Food SI • Primary TET',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Sign In',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Mobile Number',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        readOnly: _awaitingOtp,
                        maxLength: 10,
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: '98XXX XXXXX',
                          prefixIcon: Container(
                            width: 56,
                            alignment: Alignment.center,
                            child: Text(
                              '+91',
                              style: AppTheme.monoStyle(
                                size: 15,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_awaitingOtp) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: const InputDecoration(
                            counterText: '',
                            hintText: 'Enter 6-digit OTP',
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _loading
                                ? null
                                : () {
                                    _otpController.clear();
                                    setState(() => _awaitingOtp = false);
                                  },
                            child: const Text('Change Number'),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loading ? null : _handlePhoneSubmit,
                        child: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _awaitingOtp
                                    ? 'Verify & Sign In'
                                    : 'Continue with OTP →',
                              ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            Expanded(child: Divider()),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('or'),
                            ),
                            Expanded(child: Divider()),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _loading ? null : _handleGoogle,
                        icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                        label: const Text('Continue with Google'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              TextButton(
                onPressed: _handleGuest,
                child: const Text('Explore as Guest'),
              ),
              const SizedBox(height: 4),
              Text(
                'By continuing, you agree to Terms & Privacy Policy.',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
