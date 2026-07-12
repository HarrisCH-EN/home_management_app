import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:home_management_app/core/theme/typography.dart';
import 'package:home_management_app/data/providers/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final bool showDebugVerificationCodes;

  const LoginScreen({
    super.key,
    this.showDebugVerificationCodes = kDebugMode,
  });

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

enum _AuthMode { signIn, register }

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  final _registerPhoneController = TextEditingController();
  final _registerUsernameController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _registerConfirmPasswordController = TextEditingController();

  bool _isLoading = false;
  _AuthMode _mode = _AuthMode.signIn;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    _registerPhoneController.dispose();
    _registerUsernameController.dispose();
    _registerPasswordController.dispose();
    _registerConfirmPasswordController.dispose();
    super.dispose();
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

  Future<void> _handleSignIn() async {
    final s = S(ref.read(l10nProvider));
    final login = _loginController.text.trim();
    final password = _passwordController.text.trim();

    if (login.isEmpty) {
      _showMessage(
        s.isZh ? '请输入手机号或用户名' : 'Please enter your phone number or username',
        isError: true,
      );
      return;
    }
    if (password.isEmpty) {
      _showMessage(
        s.isZh ? '请输入密码' : 'Please enter your password',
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
      _showMessage(
        s.isZh ? '登录失败，请检查账号和密码' : 'Sign in failed. Please check your credentials.',
        isError: true,
      );
      return;
    }

    _showMessage(s.isZh ? '登录成功' : 'Signed in');
    context.go(AppRoutes.home);
  }

  Future<void> _handleRegister() async {
    final s = S(ref.read(l10nProvider));
    final phone = _registerPhoneController.text.trim();
    final username = _registerUsernameController.text.trim();
    final password = _registerPasswordController.text.trim();
    final confirmPassword = _registerConfirmPasswordController.text.trim();

    if (phone.isEmpty) {
      _showMessage(s.loginPhoneRequired, isError: true);
      return;
    }
    if (username.isEmpty) {
      _showMessage(s.isZh ? '请输入用户名' : 'Please enter a username', isError: true);
      return;
    }
    if (password.length < 4) {
      _showMessage(s.isZh ? '密码至少 4 位' : 'Password must be at least 4 characters', isError: true);
      return;
    }
    if (password != confirmPassword) {
      _showMessage(s.isZh ? '两次输入的密码不一致' : 'Passwords do not match', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    final success = await ref.read(authStateProvider.notifier).registerLocally(
      phone: phone,
      username: username,
      password: password,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!success) {
      _showMessage(
        s.isZh ? '注册失败，请检查手机号或用户名是否已被使用' : 'Sign up failed. Please check whether the phone number or username is already in use.',
        isError: true,
      );
      return;
    }

    _showMessage(s.isZh ? '账号创建成功，已进入本地模式' : 'Account created. Local mode is ready.');
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final s = S(ref.watch(l10nProvider));

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: AppColors.primaryFixed,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(
                          Icons.inventory_2_rounded,
                          size: 42,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      s.loginTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTextStyles.headlineFont,
                        fontFamilyFallback: AppTextStyles.headlineFontFallback,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.isZh
                          ? '家庭物品管理 1.0 · 本地优先'
                          : 'Household Item Manager 1.0 · Local-first single-user edition',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
                        fontFamilyFallback: AppTextStyles.bodyFontFallback,
                        fontSize: 14,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.isZh
                          ? '核心流程完全本地运行，AI 导入仍依赖外部 AI 服务'
                          : 'Core flows run locally on-device; AI import still relies on an external AI service.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTextStyles.bodyFont,
                        fontFamilyFallback: AppTextStyles.bodyFontFallback,
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _ModeToggle(
                      mode: _mode,
                      onChanged: (mode) {
                        if (_isLoading || _mode == mode) return;
                        setState(() => _mode = mode);
                      },
                      s: s,
                    ),
                    const SizedBox(height: 20),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _mode == _AuthMode.signIn
                          ? _SignInPane(
                              key: const ValueKey('signInPane'),
                              s: s,
                              loginController: _loginController,
                              passwordController: _passwordController,
                              isLoading: _isLoading,
                              onSubmit: _handleSignIn,
                              onSwitchToRegister: () {
                                if (_isLoading) return;
                                setState(() => _mode = _AuthMode.register);
                              },
                            )
                          : _RegisterPane(
                              key: const ValueKey('registerPane'),
                              s: s,
                              phoneController: _registerPhoneController,
                              usernameController: _registerUsernameController,
                              passwordController: _registerPasswordController,
                              confirmPasswordController: _registerConfirmPasswordController,
                              isLoading: _isLoading,
                              onSubmit: _handleRegister,
                              onSwitchToSignIn: () {
                                if (_isLoading) return;
                                setState(() => _mode = _AuthMode.signIn);
                              },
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
}

class _ModeToggle extends StatelessWidget {
  final _AuthMode mode;
  final ValueChanged<_AuthMode> onChanged;
  final S s;

  const _ModeToggle({
    required this.mode,
    required this.onChanged,
    required this.s,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeButton(
              label: s.isZh ? '登录' : 'Sign In',
              buttonKey: const Key('auth_mode_sign_in'),
              selected: mode == _AuthMode.signIn,
              onTap: () => onChanged(_AuthMode.signIn),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _ModeButton(
              label: s.isZh ? '注册' : 'Register',
              buttonKey: const Key('auth_mode_register'),
              selected: mode == _AuthMode.register,
              onTap: () => onChanged(_AuthMode.register),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Key? buttonKey;

  const _ModeButton({
    this.buttonKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: buttonKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTextStyles.bodyFont,
              fontFamilyFallback: AppTextStyles.bodyFontFallback,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.onPrimary : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _SignInPane extends StatelessWidget {
  final S s;
  final TextEditingController loginController;
  final TextEditingController passwordController;
  final bool isLoading;
  final Future<void> Function() onSubmit;
  final VoidCallback onSwitchToRegister;

  const _SignInPane({
    super.key,
    required this.s,
    required this.loginController,
    required this.passwordController,
    required this.isLoading,
    required this.onSubmit,
    required this.onSwitchToRegister,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PaneHeader(
          title: s.isZh ? '欢迎回来' : 'Welcome back',
          subtitle: s.isZh
              ? '使用手机号或用户名加密码登录'
              : 'Sign in with your phone number or username and password',
        ),
        _AuthTextField(
          fieldKey: const Key('login_identifier_field'),
          controller: loginController,
          label: s.isZh ? '手机号或用户名' : 'Phone or Username',
          hint: s.isZh ? '输入手机号或用户名' : 'Enter your phone number or username',
          prefixIcon: Icons.person_outline,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          fieldKey: const Key('login_password_field'),
          controller: passwordController,
          label: s.isZh ? '密码' : 'Password',
          hint: s.isZh ? '输入密码' : 'Enter your password',
          prefixIcon: Icons.lock_outline,
          obscureText: true,
        ),
        const SizedBox(height: 18),
        _SubmitButton(
          label: s.isZh ? '登录' : 'Sign In',
          buttonKey: const Key('login_submit_button'),
          isLoading: isLoading,
          onPressed: onSubmit,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: isLoading ? null : onSwitchToRegister,
          child: Text(s.isZh ? '还没有账号？去注册' : 'Need an account? Create one'),
        ),
      ],
    );
  }
}

class _RegisterPane extends StatelessWidget {
  final S s;
  final TextEditingController phoneController;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool isLoading;
  final Future<void> Function() onSubmit;
  final VoidCallback onSwitchToSignIn;

  const _RegisterPane({
    super.key,
    required this.s,
    required this.phoneController,
    required this.usernameController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.isLoading,
    required this.onSubmit,
    required this.onSwitchToSignIn,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PaneHeader(
          title: s.isZh ? '创建本地账号' : 'Create a local account',
          subtitle: s.isZh
              ? '使用手机号 + 自定义用户名 + 密码注册'
              : 'Register with phone number, custom username, and password',
        ),
        _AuthTextField(
          fieldKey: const Key('register_phone_field'),
          controller: phoneController,
          label: s.loginPhone,
          hint: s.loginPhoneHint,
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          fieldKey: const Key('register_username_field'),
          controller: usernameController,
          label: s.isZh ? '用户名' : 'Username',
          hint: s.isZh ? '设置一个用户名' : 'Choose a username',
          prefixIcon: Icons.badge_outlined,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          fieldKey: const Key('register_password_field'),
          controller: passwordController,
          label: s.isZh ? '密码' : 'Password',
          hint: s.isZh ? '输入至少 4 位密码' : 'Enter a password (min. 4 chars)',
          prefixIcon: Icons.lock_outline,
          obscureText: true,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          fieldKey: const Key('register_confirm_password_field'),
          controller: confirmPasswordController,
          label: s.isZh ? '确认密码' : 'Confirm Password',
          hint: s.isZh ? '再输入一次密码' : 'Enter the password again',
          prefixIcon: Icons.verified_user_outlined,
          obscureText: true,
        ),
        const SizedBox(height: 18),
        _SubmitButton(
          label: s.isZh ? '创建账号' : 'Create Account',
          buttonKey: const Key('register_submit_button'),
          isLoading: isLoading,
          onPressed: onSubmit,
        ),
        const SizedBox(height: 12),
        Text(
          s.isZh
              ? '注册后可随时退出并重新登录，核心库存流程无需自建后端即可本地运行。'
              : 'After sign-up you can sign out and sign back in later. Core inventory flows run locally without a self-hosted backend.',
          style: TextStyle(
            fontFamily: AppTextStyles.bodyFont,
            fontFamilyFallback: AppTextStyles.bodyFontFallback,
            fontSize: 12,
            color: AppColors.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: isLoading ? null : onSwitchToSignIn,
          child: Text(s.isZh ? '已有账号？去登录' : 'Already have an account? Sign in'),
        ),
      ],
    );
  }
}

class _PaneHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _PaneHeader({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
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
  final Key? fieldKey;

  const _AuthTextField({
    this.fieldKey,
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.obscureText = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(prefixIcon),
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
  final Key? buttonKey;

  const _SubmitButton({
    this.buttonKey,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      key: buttonKey,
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

