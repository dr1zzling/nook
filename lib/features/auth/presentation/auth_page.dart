import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/nook_widgets.dart';

enum AuthMode { login, register, forgot }

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key, required this.mode});

  final AuthMode mode;

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _busy = false;
  bool _obscure = true;
  String? _error;
  String? _notice;

  bool get _isLogin => widget.mode == AuthMode.login;
  bool get _isRegister => widget.mode == AuthMode.register;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String get _title => switch (widget.mode) {
        AuthMode.login => 'Selamat datang kembali',
        AuthMode.register => 'Buat akun Nook',
        AuthMode.forgot => 'Atur ulang password',
      };

  String get _subtitle => switch (widget.mode) {
        AuthMode.login => 'Masuk untuk melanjutkan ritme fokusmu.',
        AuthMode.register => 'Satu akun untuk semua sesi dan statistikmu.',
        AuthMode.forgot => 'Kami kirim tautan reset ke emailmu.',
      };

  String get _cta => switch (widget.mode) {
        AuthMode.login => 'Masuk',
        AuthMode.register => 'Buat akun',
        AuthMode.forgot => 'Kirim tautan',
      };

  Future<void> _submit() async {
    setState(() {
      _error = null;
      _notice = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _busy = true);
    try {
      final auth = ref.read(authProvider.notifier);
      switch (widget.mode) {
        case AuthMode.login:
          await auth.signIn(_email.text, _password.text);
        case AuthMode.register:
          final signedIn = await auth.signUp(_name.text, _email.text, _password.text);
          if (!signedIn && mounted) {
            setState(() => _notice = 'Akun dibuat. Cek email untuk verifikasi, lalu masuk.');
          }
        case AuthMode.forgot:
          await auth.resetPassword(_email.text);
          if (mounted) {
            setState(() => _notice = 'Kalau email terdaftar, tautan reset sudah dikirim.');
          }
      }
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Terjadi kesalahan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.go('/welcome'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_title, style: Theme.of(context).textTheme.displayMedium),
                const SizedBox(height: 10),
                Text(
                  _subtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.62),
                      ),
                ),
                const SizedBox(height: 28),
                if (_isRegister) ...[
                  _Field(
                    label: 'Nama',
                    controller: _name,
                    hint: 'Nama panggilanmu',
                    icon: Icons.person_outline_rounded,
                    validator: (v) => (v ?? '').trim().isEmpty ? 'Nama tidak boleh kosong.' : null,
                  ),
                  const SizedBox(height: 16),
                ],
                _Field(
                  label: 'Email',
                  controller: _email,
                  hint: 'nama@email.com',
                  icon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.isEmpty) return 'Email wajib diisi.';
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
                      return 'Format email belum benar.';
                    }
                    return null;
                  },
                ),
                if (widget.mode != AuthMode.forgot) ...[
                  const SizedBox(height: 16),
                  _Field(
                    label: 'Password',
                    controller: _password,
                    hint: _isRegister ? 'Minimal 6 karakter' : 'Password kamu',
                    icon: Icons.lock_outline_rounded,
                    obscure: _obscure,
                    trailing: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                    ),
                    validator: (v) {
                      if ((v ?? '').length < 6) return 'Password minimal 6 karakter.';
                      return null;
                    },
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 18),
                  _Banner(message: _error!, error: true),
                ],
                if (_notice != null) ...[
                  const SizedBox(height: 18),
                  _Banner(message: _notice!, error: false),
                ],
                const SizedBox(height: 26),
                NookButton(
                  label: _cta,
                  loading: _busy,
                  onPressed: _submit,
                ),
                const SizedBox(height: 18),
                Center(
                  child: switch (widget.mode) {
                    AuthMode.login => _LinkRow(
                        text: 'Belum punya akun?',
                        action: 'Buat akun',
                        onTap: () => context.go('/register'),
                      ),
                    AuthMode.register => _LinkRow(
                        text: 'Sudah punya akun?',
                        action: 'Masuk',
                        onTap: () => context.go('/login'),
                      ),
                    AuthMode.forgot => _LinkRow(
                        text: 'Ingat passwordnya?',
                        action: 'Masuk',
                        onTap: () => context.go('/login'),
                      ),
                  },
                ),
                if (_isLogin) ...[
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton(
                      onPressed: () => context.go('/forgot'),
                      child: Text(
                        'Lupa password',
                        style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.55)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    required this.hint,
    required this.icon,
    this.validator,
    this.obscure = false,
    this.trailing,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final String? Function(String?)? validator;
  final bool obscure;
  final Widget? trailing;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          validator: validator,
          autofillHints: const [AutofillHints.email],
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20),
            suffixIcon: trailing,
          ),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.message, required this.error});

  final String message;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final bg = error ? NookColors.terracotta.withValues(alpha: 0.12) : NookColors.lime.withValues(alpha: 0.5);
    final fg = error ? NookColors.terracotta : NookColors.ink;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(error ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded, size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.text, required this.action, required this.onTap});

  final String text;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurface.withValues(alpha: 0.6),
              ),
        ),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            minimumSize: const Size(0, 40),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(action),
        ),
      ],
    );
  }
}
