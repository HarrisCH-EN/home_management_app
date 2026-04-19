import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/providers/auth_providers.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:image_picker/image_picker.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

enum _LoginMode { password, phoneCode, register, profileSetup, resetPassword }

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  final _setupUsernameController = TextEditingController();
  final _setupPasswordController = TextEditingController();
  final _resetPhoneController = TextEditingController();
  final _resetCodeController = TextEditingController();
  final _resetPasswordController = TextEditingController();

  bool _isLoading = false;
  String? _avatarPath;
  _LoginMode _mode = _LoginMode.password;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    _loginController.dispose();
    _passwordController.dispose();
    _setupUsernameController.dispose();
    _setupPasswordController.dispose();
    _resetPhoneController.dispose();
    _resetCodeController.dispose();
    _resetPasswordController.dispose();
    super.dispose();
  }

  void _syncModeWithSession() {
    final needsProfileSetup = ref.read(currentUserNeedsProfileSetupProvider);
    if (needsProfileSetup && _mode != _LoginMode.profileSetup) {
      setState(() {
        _mode = _LoginMode.profileSetup;
      });
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.tertiary : null,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _avatarPath = picked.path;
    });
  }

  Future<void> _sendLoginCode() async {
    final s = S(ref.read(l10nProvider));
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      _showMessage(s.loginPhoneRequired, isError: true);
      return;
    }
    setState(() => _isLoading = true);
    final code = await ref.read(authStateProvider.notifier).sendPhoneCode(phone);
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (code == null) {
      _showMessage(s.loginFailed, isError: true);
      return;
    }
    _showMessage(s.isZh ? '验证码：$code' : 'Verification code: $code');
  }

  Future<void> _handlePhoneCodeLogin() async {
    final s = S(ref.read(l10nProvider));
    final phone = _phoneController.text.trim();
    final code = _codeController.text.trim();
    if (phone.isEmpty) {
      _showMessage(s.loginPhoneRequired, isError: true);
      return;
    }
    if (code.isEmpty) {
      _showMessage(s.loginCodeRequired, isError: true);
      return;
    }

    setState(() => _isLoading = true);
    final success = await ref
        .read(authStateProvider.notifier)
        .loginWithPhoneCode(phone, code);
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (!success) {
      _showMessage(
        s.isZh ? '登录失败，请确认手机号已注册' : 'Sign in failed. Please confirm this phone is registered.',
        isError: true,
      );
      return;
    }
    _syncModeWithSession();
    if (!ref.read(currentUserNeedsProfileSetupProvider)) {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _sendRegistrationCode() async {
    final s = S(ref.read(l10nProvider));
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      _showMessage(s.loginPhoneRequired, isError: true);
      return;
    }
    setState(() => _isLoading = true);
    final code = await ref.read(authStateProvider.notifier).sendRegistrationCode(phone);
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (code == null) {
      _showMessage(
        s.isZh ? '发送失败，请确认手机号未注册' : 'Send failed. Please confirm this phone is not registered.',
        isError: true,
      );
      return;
    }
    _showMessage(s.isZh ? '注册验证码：$code' : 'Registration code: $code');
  }

  Future<void> _handleRegister() async {
    final s = S(ref.read(l10nProvider));
    final phone = _phoneController.text.trim();
    final code = _codeController.text.trim();
    if (phone.isEmpty) {
      _showMessage(s.loginPhoneRequired, isError: true);
      return;
    }
    if (code.isEmpty) {
      _showMessage(s.loginCodeRequired, isError: true);
      return;
    }

    setState(() => _isLoading = true);
    final success = await ref
        .read(authStateProvider.notifier)
        .registerWithPhoneCode(phone, code);
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (!success) {
      _showMessage(
        s.isZh ? '注册失败，请确认手机号未被使用' : 'Registration failed. Please confirm this phone is unused.',
        isError: true,
      );
      return;
    }
    _syncModeWithSession();
  }

  Future<void> _handlePasswordLogin() async {
    final s = S(ref.read(l10nProvider));
    final login = _loginController.text.trim();
    final password = _passwordController.text;
    if (login.isEmpty) {
      _showMessage(
        s.isZh ? '请输入用户名或手机号' : 'Please enter username or phone number',
        isError: true,
      );
      return;
    }
    if (password.isEmpty) {
      _showMessage(
        s.isZh ? '请输入密码' : 'Please enter password',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);
    final success = await ref.read(authStateProvider.notifier).loginWithPassword(
      login: login,
      password: password,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (!success) {
      _showMessage(s.loginFailed, isError: true);
      return;
    }
    _syncModeWithSession();
    if (!ref.read(currentUserNeedsProfileSetupProvider)) {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _handleProfileSetup() async {
    final s = S(ref.read(l10nProvider));
    final username = _setupUsernameController.text.trim();
    final password = _setupPasswordController.text.trim();
    if (username.isEmpty) {
      _showMessage(s.isZh ? '请输入用户名' : 'Please enter username', isError: true);
      return;
    }
    if (password.length < 4) {
      _showMessage(
        s.isZh ? '密码至少 4 位' : 'Password must be at least 4 characters',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);
    final success = await ref.read(authStateProvider.notifier).completeProfileSetup(
      username: username,
      password: password,
      avatarPath: _avatarPath,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (!success) {
      _showMessage(s.loginFailed, isError: true);
      return;
    }
    context.go(AppRoutes.home);
  }

  Future<void> _sendResetCode() async {
    final s = S(ref.read(l10nProvider));
    final phone = _resetPhoneController.text.trim();
    if (phone.isEmpty) {
      _showMessage(s.loginPhoneRequired, isError: true);
      return;
    }
    setState(() => _isLoading = true);
    final code = await ref.read(authStateProvider.notifier).sendPasswordResetCode(phone);
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (code == null) {
      _showMessage(s.loginFailed, isError: true);
      return;
    }
    _showMessage(s.isZh ? '重置验证码：$code' : 'Reset code: $code');
  }

  Future<void> _handleResetPassword() async {
    final s = S(ref.read(l10nProvider));
    final phone = _resetPhoneController.text.trim();
    final code = _resetCodeController.text.trim();
    final password = _resetPasswordController.text.trim();
    if (phone.isEmpty) {
      _showMessage(s.loginPhoneRequired, isError: true);
      return;
    }
    if (code.isEmpty) {
      _showMessage(s.loginCodeRequired, isError: true);
      return;
    }
    if (password.length < 4) {
      _showMessage(
        s.isZh ? '新密码至少 4 位' : 'New password must be at least 4 characters',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);
    final success = await ref.read(authStateProvider.notifier).resetPassword(
      phone: phone,
      code: code,
      newPassword: password,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (!success) {
      _showMessage(s.loginFailed, isError: true);
      return;
    }
    setState(() {
      _mode = _LoginMode.password;
      _loginController.text = phone;
      _passwordController.clear();
    });
    _showMessage(s.isZh ? '密码已重置，请重新登录' : 'Password reset. Please sign in.');
  }

  @override
  Widget build(BuildContext context) {
    final s = S(ref.watch(l10nProvider));
    final currentUserName = ref.watch(currentUserNameProvider);
    final currentUserPhone = ref.watch(currentUserPhoneProvider);
    final needsProfileSetup = ref.watch(currentUserNeedsProfileSetupProvider);

    if (needsProfileSetup && _mode != _LoginMode.profileSetup) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _mode = _LoginMode.profileSetup;
        });
      });
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: switch (_mode) {
                      _LoginMode.password => _SimplePasswordLoginPane(
                        key: const ValueKey('password'),
                        s: s,
                        loginController: _loginController,
                        passwordController: _passwordController,
                        isLoading: _isLoading,
                        onSubmit: _handlePasswordLogin,
                        onUsePhoneCode: () {
                          if (_isLoading) return;
                          setState(() {
                            _mode = _LoginMode.phoneCode;
                          });
                        },
                        onRegister: () {
                          if (_isLoading) return;
                          setState(() {
                            _phoneController.clear();
                            _codeController.clear();
                            _mode = _LoginMode.register;
                          });
                        },
                        onForgotPassword: () {
                          if (_isLoading) return;
                          setState(() {
                            _mode = _LoginMode.resetPassword;
                          });
                        },
                      ),
                      _LoginMode.phoneCode => _PhoneCodePane(
                        key: const ValueKey('phoneCode'),
                        s: s,
                        phoneController: _phoneController,
                        codeController: _codeController,
                        isLoading: _isLoading,
                        onSendCode: _sendLoginCode,
                        onSubmit: _handlePhoneCodeLogin,
                        title: s.isZh ? '验证码登录' : 'Code Sign In',
                        subtitle: s.isZh ? '仅限已注册手机号登录' : 'Only registered phone numbers can sign in here',
                        submitLabel: s.isZh ? '验证并登录' : 'Verify and Sign In',
                        onBack: () {
                          if (_isLoading) return;
                          setState(() {
                            _mode = _LoginMode.password;
                          });
                        },
                      ),
                      _LoginMode.register => _PhoneCodePane(
                        key: const ValueKey('register'),
                        s: s,
                        phoneController: _phoneController,
                        codeController: _codeController,
                        isLoading: _isLoading,
                        onSendCode: _sendRegistrationCode,
                        onSubmit: _handleRegister,
                        title: s.isZh ? '注册新账户' : 'Register Account',
                        subtitle: s.isZh ? '新账户只能通过手机号和验证码注册' : 'New accounts can only be created with phone and code',
                        submitLabel: s.isZh ? '注册并继续' : 'Register and Continue',
                        onBack: () {
                          if (_isLoading) return;
                          setState(() {
                            _mode = _LoginMode.password;
                          });
                        },
                      ),
                      _LoginMode.profileSetup => _ProfileSetupPane(
                        key: const ValueKey('profileSetup'),
                        s: s,
                        currentUserName: currentUserName,
                        currentUserPhone: currentUserPhone,
                        usernameController: _setupUsernameController,
                        passwordController: _setupPasswordController,
                        avatarPath: _avatarPath,
                        isLoading: _isLoading,
                        onPickAvatar: _pickAvatar,
                        onSubmit: _handleProfileSetup,
                      ),
                      _LoginMode.resetPassword => _ResetPasswordPane(
                        key: const ValueKey('resetPassword'),
                        s: s,
                        phoneController: _resetPhoneController,
                        codeController: _resetCodeController,
                        passwordController: _resetPasswordController,
                        isLoading: _isLoading,
                        onSendCode: _sendResetCode,
                        onSubmit: _handleResetPassword,
                        onBack: () {
                          if (_isLoading) return;
                          setState(() {
                            _mode = _LoginMode.password;
                          });
                        },
                      ),
                    },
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

class _SimplePasswordLoginPane extends StatelessWidget {
  final S s;
  final TextEditingController loginController;
  final TextEditingController passwordController;
  final bool isLoading;
  final Future<void> Function() onSubmit;
  final VoidCallback onUsePhoneCode;
  final VoidCallback onRegister;
  final VoidCallback onForgotPassword;

  const _SimplePasswordLoginPane({
    super.key,
    required this.s,
    required this.loginController,
    required this.passwordController,
    required this.isLoading,
    required this.onSubmit,
    required this.onUsePhoneCode,
    required this.onRegister,
    required this.onForgotPassword,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              '图标.png',
              width: 92,
              height: 92,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          s.isZh ? '登录' : 'Sign In',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTextStyles.headlineFont,
            fontFamilyFallback: AppTextStyles.headlineFontFallback,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          s.isZh ? '使用手机号/用户名和密码登录' : 'Sign in with your phone, username, and password',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTextStyles.bodyFont,
            fontFamilyFallback: AppTextStyles.bodyFontFallback,
            fontSize: 14,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        _AuthTextField(
          controller: loginController,
          label: s.isZh ? '手机号/用户名' : 'Phone or Username',
          hint: s.isZh ? '请输入手机号或用户名' : 'Enter phone or username',
          prefixIcon: Icons.person_outline,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          controller: passwordController,
          label: s.isZh ? '密码' : 'Password',
          hint: s.isZh ? '请输入密码' : 'Enter password',
          prefixIcon: Icons.lock_outline,
          obscureText: true,
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: isLoading ? null : onForgotPassword,
            child: Text(s.isZh ? '忘记密码？' : 'Forgot password?'),
          ),
        ),
        const SizedBox(height: 8),
        _SubmitButton(
          label: s.loginButton,
          isLoading: isLoading,
          onPressed: onSubmit,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: isLoading ? null : onUsePhoneCode,
          child: Text(s.isZh ? '手机号验证码登录' : 'Sign in with phone code'),
        ),
        TextButton(
          onPressed: isLoading ? null : onRegister,
          child: Text(s.isZh ? '注册新账户' : 'Register new account'),
        ),
      ],
    );
  }
}

class _PhoneCodePane extends StatelessWidget {
  final S s;
  final TextEditingController phoneController;
  final TextEditingController codeController;
  final bool isLoading;
  final Future<void> Function() onSendCode;
  final Future<void> Function() onSubmit;
  final String title;
  final String subtitle;
  final String submitLabel;
  final VoidCallback onBack;

  const _PhoneCodePane({
    super.key,
    required this.s,
    required this.phoneController,
    required this.codeController,
    required this.isLoading,
    required this.onSendCode,
    required this.onSubmit,
    required this.title,
    required this.subtitle,
    required this.submitLabel,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PaneHeader(
          title: title,
          subtitle: subtitle,
          onBack: onBack,
        ),
        _AuthTextField(
          controller: phoneController,
          label: s.loginPhone,
          hint: s.loginPhoneHint,
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          controller: codeController,
          label: s.loginCode,
          hint: s.loginCodeHint,
          prefixIcon: Icons.verified_user_outlined,
          keyboardType: TextInputType.number,
          suffix: TextButton(
            onPressed: isLoading ? null : onSendCode,
            child: Text(s.loginSendCode),
          ),
        ),
        const SizedBox(height: 18),
        _SubmitButton(
          label: submitLabel,
          isLoading: isLoading,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}

class _ProfileSetupPane extends StatelessWidget {
  final S s;
  final String currentUserName;
  final String? currentUserPhone;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final String? avatarPath;
  final bool isLoading;
  final Future<void> Function() onPickAvatar;
  final Future<void> Function() onSubmit;

  const _ProfileSetupPane({
    super.key,
    required this.s,
    required this.currentUserName,
    required this.currentUserPhone,
    required this.usernameController,
    required this.passwordController,
    required this.avatarPath,
    required this.isLoading,
    required this.onPickAvatar,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final avatarImage = avatarPath == null ? null : FileImage(File(avatarPath!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: isLoading ? null : onPickAvatar,
              child: CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.surface,
                backgroundImage: avatarImage,
                child: avatarImage == null
                    ? const Icon(Icons.add_a_photo_outlined, color: AppColors.primary)
                    : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currentUserName,
                    style: TextStyle(
                      fontFamily: AppTextStyles.bodyFont,
                      fontFamilyFallback: AppTextStyles.bodyFontFallback,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  if (currentUserPhone != null && currentUserPhone!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      currentUserPhone!,
                      style: TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
                        fontFamilyFallback: AppTextStyles.bodyFontFallback,
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _AuthTextField(
          controller: usernameController,
          label: s.isZh ? '用户名' : 'Username',
          hint: s.isZh ? '请输入用户名' : 'Enter username',
          prefixIcon: Icons.badge_outlined,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          controller: passwordController,
          label: s.isZh ? '设置密码' : 'Set Password',
          hint: s.isZh ? '至少 4 位' : 'At least 4 characters',
          prefixIcon: Icons.lock_outline,
          obscureText: true,
        ),
        const SizedBox(height: 18),
        _SubmitButton(
          label: s.isZh ? '完成设置' : 'Finish Setup',
          isLoading: isLoading,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}

class _ResetPasswordPane extends StatelessWidget {
  final S s;
  final TextEditingController phoneController;
  final TextEditingController codeController;
  final TextEditingController passwordController;
  final bool isLoading;
  final Future<void> Function() onSendCode;
  final Future<void> Function() onSubmit;
  final VoidCallback onBack;

  const _ResetPasswordPane({
    super.key,
    required this.s,
    required this.phoneController,
    required this.codeController,
    required this.passwordController,
    required this.isLoading,
    required this.onSendCode,
    required this.onSubmit,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PaneHeader(
          title: s.isZh ? '重置密码' : 'Reset Password',
          subtitle: s.isZh ? '通过手机号验证码重置密码' : 'Reset your password with a phone code',
          onBack: onBack,
        ),
        _AuthTextField(
          controller: phoneController,
          label: s.loginPhone,
          hint: s.loginPhoneHint,
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          controller: codeController,
          label: s.loginCode,
          hint: s.loginCodeHint,
          prefixIcon: Icons.verified_outlined,
          keyboardType: TextInputType.number,
          suffix: TextButton(
            onPressed: isLoading ? null : onSendCode,
            child: Text(s.loginSendCode),
          ),
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          controller: passwordController,
          label: s.isZh ? '新密码' : 'New Password',
          hint: s.isZh ? '请输入新密码' : 'Enter new password',
          prefixIcon: Icons.lock_reset_outlined,
          obscureText: true,
        ),
        const SizedBox(height: 18),
        _SubmitButton(
          label: s.isZh ? '重置密码' : 'Reset Password',
          isLoading: isLoading,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}

class _PaneHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onBack;

  const _PaneHeader({
    required this.title,
    required this.subtitle,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onBack != null)
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              visualDensity: VisualDensity.compact,
            ),
          if (onBack != null) const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTextStyles.headlineFont,
                    fontFamilyFallback: AppTextStyles.headlineFontFallback,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: AppTextStyles.bodyFont,
                    fontFamilyFallback: AppTextStyles.bodyFontFallback,
                    fontSize: 14,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffix;

  const _AuthTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(prefixIcon),
        suffixIcon: suffix,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final Future<void> Function() onPressed;

  const _SubmitButton({
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: isLoading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              label,
              style: TextStyle(
                fontFamily: AppTextStyles.bodyFont,
                fontFamilyFallback: AppTextStyles.bodyFontFallback,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}
