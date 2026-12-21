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
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleEmailAuth() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final name = _nameController.text.trim();

    if (!email.contains('@') || !email.contains('.')) {
      _showSnack('Please enter a valid email address.');
      return;
    }
    if (password.length < 6) {
      _showSnack('Password must be at least 6 characters.');
      return;
    }
    if (_isSignUp && name.isEmpty) {
      _showSnack('Please enter your full name.');
      return;
    }

    setState(() => _loading = true);
    final err = _isSignUp
        ? await AppState.instance.signUpWithEmail(
            email: email,
            password: password,
            fullName: name,
          )
        : await AppState.instance.signInWithEmail(email, password);
    if (!mounted) return;
    setState(() => _loading = false);

    if (err != null) {
      _showSnack(err);
      return;
    }
    if (AppState.instance.isLoggedIn) {
      widget.onAuthenticated();
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (!email.contains('@')) {
      _showSnack('Enter your email above first to receive a password reset link.');
      return;
    }
    setState(() => _loading = true);
    final err = await AppState.instance.sendPasswordReset(email);
    if (!mounted) return;
    setState(() => _loading = false);
    _showSnack(
      err ?? 'Password reset link sent to $email. Please check your inbox.',
    );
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
    } else {
      _showSnack('Complete Google Sign-In in the browser to continue.');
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
              const SizedBox(height: 24),
              const BrandLogoIcon(size: 64, radius: 16),
              const SizedBox(height: 14),
              Text(
                'Bengali Exam Sathi',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: AppColors.primaryFor(context),
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'WBCS • WBP • Food SI • Primary TET • ANM/GNM',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Sign In / Create Account Segmented Switch
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderFor(context)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _AuthTabBtn(
                                label: 'Sign In',
                                active: !_isSignUp,
                                onTap: () => setState(() => _isSignUp = false),
                              ),
                            ),
                            Expanded(
                              child: _AuthTabBtn(
                                label: 'Create Account',
                                active: _isSignUp,
                                onTap: () => setState(() => _isSignUp = true),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      if (_isSignUp) ...[
                        Text(
                          'Full Name',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            hintText: 'e.g., Anirban Sen',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      Text(
                        'Email Address',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          hintText: 'you@example.com',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Text(
                        'Password',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        onSubmitted: (_) => _handleEmailAuth(),
                        decoration: InputDecoration(
                          hintText: 'Min 6 characters',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () =>
                                setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                      ),

                      if (!_isSignUp)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _loading ? null : _handleForgotPassword,
                            child: const Text('Forgot Password?'),
                          ),
                        )
                      else
                        const SizedBox(height: 14),

                      ElevatedButton(
                        onPressed: _loading ? null : _handleEmailAuth,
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
                                _isSignUp
                                    ? 'Create Free Account →'
                                    : 'Sign In →',
                              ),
                      ),

                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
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
              const SizedBox(height: 20),
              TextButton(
                onPressed: _loading ? null : _handleGuest,
                child: const Text('Explore as Guest (Offline Sync Later)'),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: _loading ? null : () => openPrivacyPolicy(context),
                child: Text(
                  'Terms & Privacy Policy',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontSize: 12.5,
                        color: AppColors.primaryFor(context),
                        decoration: TextDecoration.underline,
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

class _AuthTabBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _AuthTabBtn({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.bengalIndigo : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: 13.5,
                color: active ? Colors.white : AppColors.mutedFor(context),
              ),
        ),
      ),
    );
  }
}
