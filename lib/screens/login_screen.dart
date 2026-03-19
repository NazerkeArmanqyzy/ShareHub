import 'package:flutter/material.dart';

import '../services/app_controller.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isSendingResetEmail = false;
  bool _isResendingVerification = false;
  bool _showResendVerification = false;

  @override
  void initState() {
    super.initState();
    final resetEmail = AppController.instance.passwordResetEmail;
    if (resetEmail != null && resetEmail.isNotEmpty) {
      _emailController.text = resetEmail;
    }
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _showResendVerification = false;
    });
    final result = await AuthService.instance.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _showResendVerification = result.requiresEmailVerification;
    });
    if (!result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? AppAuthStrings.signInFailed),
        ),
      );
      if (result.requiresEmailVerification) {
        Navigator.pushNamed(context, AppConstants.emailVerification);
      }
      return;
    }
    await AppController.instance.clearPasswordResetState();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppConstants.authGate,
      (route) => false,
    );
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your email first.')),
      );
      return;
    }
    setState(() => _isSendingResetEmail = true);
    final result = await AuthService.instance.sendPasswordResetEmail(email);
    if (!mounted) return;
    if (result.isSuccess) {
      await AppController.instance.markPasswordResetRequested(email);
    }
    if (!mounted) return;
    setState(() => _isSendingResetEmail = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.isSuccess
              ? '${AppAuthStrings.passwordResetSent} ${AppAuthStrings.passwordResetCheckInbox}'
              : result.message ?? AppAuthStrings.unknownError,
        ),
      ),
    );
  }

  Future<void> _resendVerification() async {
    setState(() => _isResendingVerification = true);
    final result = await AuthService.instance.resendEmailVerification();
    if (!mounted) return;
    setState(() => _isResendingVerification = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message ?? AppAuthStrings.unknownError),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor(context),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedBuilder(
                      animation: AppController.instance,
                      builder: (context, _) {
                        final controller = AppController.instance;
                        if (controller.hasCompletedPasswordReset) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: _AuthStatusCard(
                              title: AppAuthStrings.passwordResetCompleted,
                              message: AppAuthStrings.passwordResetLoginPrompt,
                              actionLabel:
                                  AppAuthStrings.passwordResetContinueAction,
                              isSuccess: true,
                              onAction: () async {
                                await AppController.instance
                                    .clearPasswordResetState();
                                if (!mounted) return;
                                _passwordFocusNode.requestFocus();
                              },
                            ),
                          );
                        }
                        if (controller.hasPendingPasswordReset) {
                          final email = controller.passwordResetEmail;
                          final resetMessage = email == null || email.isEmpty
                              ? AppAuthStrings.passwordResetCheckInbox
                              : 'We sent password reset instructions to $email. ${AppAuthStrings.passwordResetCheckInbox}';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: _AuthStatusCard(
                              title: AppAuthStrings.passwordResetPendingTitle,
                              message: resetMessage,
                              actionLabel:
                                  AppAuthStrings.passwordResetPendingAction,
                              onAction: () async {
                                await AppController.instance
                                    .markPasswordResetCompleted();
                              },
                              secondaryActionLabel: 'Send Again',
                              onSecondaryAction: _isSendingResetEmail
                                  ? null
                                  : _forgotPassword,
                              isLoading: _isSendingResetEmail,
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                    const _AuthHeader(
                      title: 'Sign In',
                      subtitle:
                          'Sign in to continue browsing, renting, and listing nearby items.',
                    ),
                    const SizedBox(height: 28),
                    _AuthField(
                      controller: _emailController,
                      label: 'Email',
                      hintText: 'you@example.com',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.email_outlined,
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 16),
                    _AuthField(
                      controller: _passwordController,
                      label: 'Password',
                      hintText: 'Enter your password',
                      prefixIcon: Icons.lock_outline_rounded,
                      focusNode: _passwordFocusNode,
                      obscureText: _obscurePassword,
                      validator: (value) {
                        if ((value ?? '').isEmpty) {
                          return 'Enter your password.';
                        }
                        return null;
                      },
                      suffixIcon: GestureDetector(
                        onTap: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        child: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textHint,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed:
                            _isLoading || _isSendingResetEmail ? null : _forgotPassword,
                        child: _isSendingResetEmail
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Forgot password?'),
                      ),
                    ),
                    if (_showResendVerification) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              AppAuthStrings.unverifiedEmail,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: _isResendingVerification
                                  ? null
                                  : _resendVerification,
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 0),
                                tapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: _isResendingVerification
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Resend email'),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Sign In',
                      onTap: _isLoading ? null : _login,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: GestureDetector(
                        onTap: _isLoading
                            ? null
                            : () => Navigator.pushNamed(
                                  context,
                                  AppConstants.signup,
                                ),
                        child: const Text.rich(
                          TextSpan(
                            text: 'Need an account? ',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                            children: [
                              TextSpan(
                                text: 'Create one',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Enter your email.';
    }
    const emailPattern = r'^[^\s@]+@[^\s@]+\.[^\s@]+$';
    if (!RegExp(emailPattern).hasMatch(email)) {
      return AppAuthStrings.invalidEmail;
    }
    return null;
  }
}

class _AuthHeader extends StatelessWidget {
  const _AuthHeader({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            Icons.lock_person_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          title,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 15,
            height: 1.45,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.controller,
    required this.label,
    required this.hintText,
    required this.prefixIcon,
    required this.validator,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.suffixIcon,
    this.focusNode,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final IconData prefixIcon;
  final String? Function(String?) validator;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final FocusNode? focusNode;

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
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: Icon(
              prefixIcon,
              size: 20,
              color: AppColors.textHint,
            ),
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

class _AuthStatusCard extends StatelessWidget {
  const _AuthStatusCard({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.isLoading = false,
    this.isSuccess = false,
  });

  final String title;
  final String message;
  final String actionLabel;
  final Future<void> Function() onAction;
  final String? secondaryActionLabel;
  final Future<void> Function()? onSecondaryAction;
  final bool isLoading;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final accentColor = isSuccess ? const Color(0xFF10B981) : AppColors.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isSuccess ? Icons.check_circle_outline : Icons.mark_email_read_outlined,
                  color: accentColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: actionLabel,
                  onTap: isLoading ? null : () => onAction(),
                  isLoading: isLoading,
                  color: accentColor,
                  height: 48,
                ),
              ),
              if (secondaryActionLabel != null && onSecondaryAction != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: SecondaryButton(
                    label: secondaryActionLabel!,
                    onTap: isLoading ? null : () => onSecondaryAction!(),
                    height: 48,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
