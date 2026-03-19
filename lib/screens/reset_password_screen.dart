import 'package:flutter/material.dart';

import '../services/app_controller.dart';
import '../services/auth_link_handler.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    this.args,
  });

  final PasswordResetRouteArgs? args;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isVerifyingLink = true;
  bool _isSubmitting = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;

  String get _email => widget.args?.email?.trim() ?? '';
  String get _oobCode => widget.args?.oobCode.trim() ?? '';

  @override
  void initState() {
    super.initState();
    _verifyLink();
  }

  Future<void> _verifyLink() async {
    if (_oobCode.isEmpty) {
      setState(() {
        _isVerifyingLink = false;
        _errorMessage = AppAuthStrings.passwordResetInvalidCode;
      });
      return;
    }

    final result = await AuthService.instance.verifyPasswordResetCode(_oobCode);
    if (!mounted) return;
    setState(() {
      _isVerifyingLink = false;
      _errorMessage = result.isSuccess ? null : result.message;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final result = await AuthService.instance.confirmPasswordReset(
      code: _oobCode,
      newPassword: _passwordController.text.trim(),
    );
    if (!mounted) return;

    setState(() => _isSubmitting = false);
    if (!result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? AppAuthStrings.passwordResetConfirmFailed),
        ),
      );
      return;
    }

    await AppController.instance.markPasswordResetCompleted(
      email: _email.isEmpty ? null : _email,
    );
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppConstants.authGate,
      (route) => false,
    );
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final surfaceColor = AppTheme.surfaceColor(context);
    final textColor = AppTheme.primaryTextColor(context);
    final secondaryTextColor = AppTheme.secondaryTextColor(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor(context),
      appBar: AppBar(
        title: const Text('Reset Password'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppTheme.borderColor(context)),
                ),
                child: _isVerifyingLink
                    ? const _ResetLoadingState()
                    : _errorMessage != null
                        ? _ResetErrorState(message: _errorMessage!)
                        : Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Choose a New Password',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _email.isEmpty
                                      ? AppAuthStrings.passwordResetReady
                                      : 'Choose a new password for $_email.',
                                  style: TextStyle(
                                    fontSize: 15,
                                    height: 1.5,
                                    color: secondaryTextColor,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  decoration: InputDecoration(
                                    labelText: 'New Password',
                                    hintText: 'Enter your new password',
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(
                                        () => _obscurePassword = !_obscurePassword,
                                      ),
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    final password = value?.trim() ?? '';
                                    if (password.isEmpty) {
                                      return 'Enter your new password.';
                                    }
                                    if (password.length < 6) {
                                      return AppAuthStrings.resetPasswordTooShort;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _confirmPasswordController,
                                  obscureText: _obscureConfirmPassword,
                                  decoration: InputDecoration(
                                    labelText: 'Confirm Password',
                                    hintText: 'Re-enter your new password',
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(
                                        () => _obscureConfirmPassword =
                                            !_obscureConfirmPassword,
                                      ),
                                      icon: Icon(
                                        _obscureConfirmPassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    final confirmPassword = value?.trim() ?? '';
                                    if (confirmPassword.isEmpty) {
                                      return 'Confirm your new password.';
                                    }
                                    if (confirmPassword !=
                                        _passwordController.text.trim()) {
                                      return AppAuthStrings.passwordsDoNotMatch;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 24),
                                PrimaryButton(
                                  label: 'Save New Password',
                                  onTap: _isSubmitting ? null : _submit,
                                  isLoading: _isSubmitting,
                                ),
                                const SizedBox(height: 12),
                                SecondaryButton(
                                  label: 'Back to Sign In',
                                  onTap: () => Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    AppConstants.authGate,
                                    (route) => false,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  AppAuthStrings.passwordResetLoginPrompt,
                                  style: TextStyle(
                                    color: textColor.withValues(alpha: 0.72),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResetLoadingState extends StatelessWidget {
  const _ResetLoadingState();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 36,
          height: 36,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
        SizedBox(height: 18),
        Text(
          'Opening Reset Link',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 10),
        Text(
          'Please wait while we verify your password reset request.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ResetErrorState extends StatelessWidget {
  const _ResetErrorState({
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reset Link Unavailable',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          message,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            color: AppTheme.secondaryTextColor(context),
          ),
        ),
        const SizedBox(height: 24),
        SecondaryButton(
          label: 'Back to Sign In',
          onTap: () => Navigator.pushNamedAndRemoveUntil(
            context,
            AppConstants.authGate,
            (route) => false,
          ),
        ),
      ],
    );
  }
}
