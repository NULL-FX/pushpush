import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../../../../core/widgets/racing_background.dart';
import '../providers/auth_providers.dart';

/// 邮箱注册 / 登录页。
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _nameController = TextEditingController();

  bool _registerMode = false;
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final notifier = ref.read(authProvider.notifier);

    String? error;
    if (_registerMode) {
      if (_confirmController.text != password) {
        error = '两次输入的密码不一致';
      } else {
        error = await notifier.register(
          email: email,
          password: password,
          displayName: _nameController.text,
        );
      }
    } else {
      error = await notifier.signIn(email: email, password: password);
    }

    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error == null && context.mounted) context.go('/');
  }

  void _continueOffline() {
    ref.read(authProvider.notifier).continueAsGuest();
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RacingBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.fromLTRB(32, 28, 32, 28),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E0E11).withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accent.withValues(alpha: 0.10),
                      blurRadius: 48,
                      offset: const Offset(0, 16),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const BrandLogo(size: 38),
                        const SizedBox(width: 12),
                        const BrandWordmark(fontSize: 24),
                        const Spacer(),
                        Text(
                          'RACE DATA',
                          style: TextStyle(
                            fontSize: 9,
                            letterSpacing: 1.6,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.28),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _registerMode ? '创建账号' : '登录',
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '使用邮箱登录，圈速与赛道数据随账号保存；登录后可在多端查看（同步服务即将上线）。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.5),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _Field(
                      controller: _emailController,
                      label: '邮箱',
                      hint: 'you@example.com',
                      icon: Icons.alternate_email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    if (_registerMode) ...[
                      const SizedBox(height: 12),
                      _Field(
                        controller: _nameController,
                        label: '昵称（可选）',
                        hint: '显示在数据页的名字',
                        icon: Icons.person_outline,
                      ),
                    ],
                    const SizedBox(height: 12),
                    _Field(
                      controller: _passwordController,
                      label: '密码',
                      hint: '至少 6 位',
                      icon: Icons.lock_outline,
                      obscure: _obscure,
                      trailing: IconButton(
                        tooltip: _obscure ? '显示密码' : '隐藏密码',
                        icon: Icon(
                          _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 18,
                          color: Colors.white.withValues(alpha: 0.4),
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    if (_registerMode) ...[
                      const SizedBox(height: 12),
                      _Field(
                        controller: _confirmController,
                        label: '确认密码',
                        hint: '再次输入密码',
                        icon: Icons.lock_reset_outlined,
                        obscure: _obscure,
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.error_outline, size: 15, color: theme.colorScheme.error),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _error!,
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 46,
                      child: FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: _busy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(_registerMode ? '注册并登录' : '登录'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                                _registerMode = !_registerMode;
                                _error = null;
                              }),
                      child: Text(_registerMode ? '已有账号？直接登录' : '没有账号？使用邮箱注册'),
                    ),
                    const Divider(height: 28, color: Color(0x1AFFFFFF)),
                    TextButton.icon(
                      onPressed: _busy ? null : _continueOffline,
                      icon: const Icon(Icons.cloud_off_outlined, size: 16),
                      label: const Text('暂不登录，离线使用'),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '离线模式下数据仅保存在本机。账号密码使用 PBKDF2 加盐哈希存储，不上传服务器。',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.32),
                        height: 1.5,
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

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.trailing,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      // 邮箱与密码关闭自动更正/联想，避免输入内容被输入法缓存。
      autocorrect: false,
      enableSuggestions: false,
      style: const TextStyle(fontSize: 13.5),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 18),
        suffixIcon: trailing,
        isDense: true,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.03),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        ),
      ),
    );
  }
}
