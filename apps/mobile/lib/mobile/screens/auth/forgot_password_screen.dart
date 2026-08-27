import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:smart_grocery_ai/mobile/app/routes.dart';
import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/providers/auth_provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // step: 'email' → 'otp' → 'reset' → 'done'
  String _step;
  final _emailCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String _email = '';
  String _otp = '';
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  String? _info;
  String? _error;

  _ForgotPasswordScreenState() : _step = 'email';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Handle incoming extra from OTP screen (reset flow)
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    if (extra != null && extra['step'] == 'reset') {
      _email = extra['email'] as String? ?? '';
      _otp = extra['otp'] as String? ?? '';
      _step = 'reset';
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _otpCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Email is required');
      return;
    }
    final reg = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!reg.hasMatch(email)) {
      setState(() => _error = 'Enter a valid email');
      return;
    }

    setState(() { _error = null; _info = null; });
    final auth = context.read<AuthProvider>();
    final ok = await auth.forgotPassword(email);
    if (!mounted) return;

    if (ok) {
      _email = email;
      setState(() {
        _step = 'otp';
        _info = 'A 6-digit code was sent to $email';
      });
    } else {
      setState(() => _error = auth.errorMessage ?? 'Failed to send code');
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpCtrl.text.trim();
    if (otp.length < 6) {
      setState(() => _error = 'Enter the 6-digit code');
      return;
    }
    _otp = otp;
    setState(() { _step = 'reset'; _error = null; });
  }

  Future<void> _resetPassword() async {
    final newPass = _passCtrl.text;
    final confirm = _confirmCtrl.text;
    if (newPass.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters');
      return;
    }
    if (newPass != confirm) {
      setState(() => _error = 'Passwords do not match');
      return;
    }

    final auth = context.read<AuthProvider>();
    final ok = await auth.resetPassword(
      email: _email,
      otp: _otp,
      newPassword: newPass,
    );
    if (!mounted) return;
    if (ok) {
      setState(() { _step = 'done'; _error = null; });
    } else {
      setState(() => _error = auth.errorMessage ?? 'Reset failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _AuthHeader(
              title: 'Reset password 🔑',
              subtitle: 'We\'ll send you a verification code',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_info != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(_info!,
                          style: const TextStyle(
                              color: AppTheme.primaryHover,
                              fontWeight: FontWeight.w600)),
                    ),
                  if (_error != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(_error!,
                          style: const TextStyle(
                              color: AppTheme.danger,
                              fontWeight: FontWeight.w600)),
                    ),

                  // ── Step: email ──
                  if (_step == 'email') ...[
                    _AuthField(
                      controller: _emailCtrl,
                      label: 'Email address',
                      hint: 'you@example.com',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: auth.loading ? null : _sendOtp,
                        child: auth.loading
                            ? const SizedBox(width: 22, height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                            : const Text('Send Reset Code'),
                      ),
                    ),
                  ],

                  // ── Step: OTP ──
                  if (_step == 'otp') ...[
                    _AuthField(
                      controller: _otpCtrl,
                      label: '6-digit code',
                      hint: '123456',
                      icon: Icons.shield_outlined,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _verifyOtp,
                        child: const Text('Verify Code'),
                      ),
                    ),
                  ],

                  // ── Step: reset ──
                  if (_step == 'reset') ...[
                    _AuthField(
                      controller: _passCtrl,
                      label: 'New password',
                      hint: 'Min 6 characters',
                      icon: Icons.lock_outline,
                      obscureText: _obscureNew,
                      suffix: IconButton(
                        icon: Icon(
                          _obscureNew ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          size: 20, color: AppTheme.textSecondary,
                        ),
                        onPressed: () => setState(() => _obscureNew = !_obscureNew),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _AuthField(
                      controller: _confirmCtrl,
                      label: 'Confirm password',
                      hint: 'Re-enter new password',
                      icon: Icons.lock_outline,
                      obscureText: _obscureConfirm,
                      suffix: IconButton(
                        icon: Icon(
                          _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          size: 20, color: AppTheme.textSecondary,
                        ),
                        onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: auth.loading ? null : _resetPassword,
                        child: auth.loading
                            ? const SizedBox(width: 22, height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                            : const Text('Reset Password'),
                      ),
                    ),
                  ],

                  // ── Step: done ──
                  if (_step == 'done') ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(children: [
                        const Text('✅', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 16),
                        const Text('Password reset successfully!',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800),
                            textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        Text('You can now sign in with your new password.',
                            style: TextStyle(color: AppTheme.textSecondary),
                            textAlign: TextAlign.center),
                      ]),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => context.go(AppRoutes.login),
                        child: const Text('Sign In'),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  if (_step != 'done')
                    TextButton.icon(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_ios, size: 14),
                      label: const Text('Back to Sign In'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared auth widgets
// ─────────────────────────────────────────────────────────────────────────────

class _AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _AuthHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF059669), Color(0xFF047857), Color(0xFF065F46)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      padding: EdgeInsets.fromLTRB(
        28,
        MediaQuery.of(context).padding.top + 48,
        28,
        40,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo badge
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: const Center(
              child: Text('🛒', style: TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffix;
  final void Function(String)? onFieldSubmitted;

  const _AuthField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.suffix,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          onFieldSubmitted: onFieldSubmitted,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20, color: AppTheme.textSecondary),
            suffixIcon: suffix,
          ),
        ),
      ],
    );
  }
}

