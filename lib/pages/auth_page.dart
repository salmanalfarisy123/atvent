import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_colors.dart';
import '../models/app_models.dart';
import '../services/app_repository.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _orgController = TextEditingController();

  bool isLogin = true;
  bool isLoading = false;
  bool obscurePassword = true;
  bool showResendVerification = false;
  UserRole registerRole = UserRole.buyer;

  final supabase = Supabase.instance.client;

  Future<void> handleAuth() async {
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty ||
        (!isLogin && _nameController.text.trim().isEmpty) ||
        (!isLogin &&
            registerRole == UserRole.partner &&
            _orgController.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua data terlebih dahulu.')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      if (isLogin) {
        await supabase.auth.signInWithPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await supabase.auth.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          data: {
            'full_name': _nameController.text.trim(),
            'role': registerRole.value,
            if (registerRole == UserRole.partner)
              'organization_name': _orgController.text.trim(),
          },
        );
      }

      if (!mounted) return;

      final user = supabase.auth.currentUser;

      if (user != null) {
        AppRepository.instance.setDemoRole(null);
        await AppRepository.instance.initializeForSession(forceRefresh: true);
        if (!mounted) return;
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      } else {
        setState(() => showResendVerification = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Registrasi berhasil. Cek inbox atau folder Spam untuk verifikasi email.',
            ),
          ),
        );
      }
    } on AuthException catch (error) {
      if (!mounted) return;

      if (error.message.toLowerCase().contains('email not confirmed')) {
        setState(() => showResendVerification = true);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _resendVerificationEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan email kamu terlebih dahulu.')),
      );
      return;
    }

    try {
      await supabase.auth.resend(
        type: OtpType.signup,
        email: email,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Email verifikasi dikirim ulang. Periksa folder Spam atau coba beberapa saat lagi.',
          ),
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim ulang: $e')),
      );
    }
  }

  Future<void> _openResetPasswordDialog() async {
    final resetEmailCtrl = TextEditingController(
      text: _emailController.text.trim(),
    );
    var sending = false;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: borderColor),
          ),
          title: const Text(
            'Reset Password',
            style: TextStyle(color: ivoryColor, fontWeight: FontWeight.w600),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Masukkan email terdaftar. Tautan untuk mengatur ulang password akan dikirim ke emailmu.',
                style: TextStyle(color: mutedTextColor, fontSize: 13),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: resetEmailCtrl,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: ivoryColor),
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'nama@email.com',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: sending ? null : () => Navigator.pop(dialogCtx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: sending
                  ? null
                  : () async {
                      final email = resetEmailCtrl.text.trim();
                      if (email.isEmpty) return;

                      setDialogState(() => sending = true);
                      try {
                        await supabase.auth.resetPasswordForEmail(email);
                        if (!mounted) return;
                        if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Link reset password dikirim. Cek Inbox/Spam email kamu.',
                            ),
                          ),
                        );
                      } on AuthException catch (e) {
                        if (!mounted) return;
                        setDialogState(() => sending = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.message)),
                        );
                      } catch (e) {
                        if (!mounted) return;
                        setDialogState(() => sending = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Gagal mengirim link: $e')),
                        );
                      }
                    },
              child: Text(sending ? 'Mengirim...' : 'Kirim Link Reset'),
            ),
          ],
        ),
      ),
    );

    resetEmailCtrl.dispose();
  }

  void _enterDemoMode(UserRole role) {
    AppRepository.instance.setDemoRole(role);
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _orgController.dispose();
    super.dispose();
  }

  Widget _modeTab(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: isLoading ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: active ? surfaceElevatedColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: active ? Border.all(color: borderColor) : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? goldColor : mutedTextColor,
              fontSize: 13.5,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleSelectorChip(UserRole role, String subtitle) {
    final selected = registerRole == role;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => registerRole = role),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected
                ? goldColor.withValues(alpha: 0.12)
                : backgroundColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? goldColor : borderColor,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                role.label,
                style: TextStyle(
                  color: selected ? goldColor : ivoryColor,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: mutedTextColor,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canGoBack = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: canGoBack
          ? AppBar(
              title: const Text('Masuk / Daftar'),
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(),
              ),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: goldColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: goldColor.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Icon(
                          Icons.confirmation_number_outlined,
                          color: goldColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'ATVENT',
                        style: TextStyle(
                          color: ivoryColor,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: backgroundColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: borderColor),
                          ),
                          child: Row(
                            children: [
                              _modeTab('Masuk', isLogin, () {
                                setState(() => isLogin = true);
                              }),
                              _modeTab('Daftar', !isLogin, () {
                                setState(() => isLogin = false);
                              }),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          isLogin ? 'Masuk ke akun' : 'Buat akun baru',
                          style: const TextStyle(
                            color: ivoryColor,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isLogin
                              ? 'Sistem otomatis mengarahkan ke dashboard Admin, Partner, atau Buyer sesuai akun.'
                              : 'Pilih peran akunmu sebagai pembeli tiket atau penyelenggara acara.',
                          style: const TextStyle(
                            color: mutedTextColor,
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (!isLogin) ...[
                          const Text(
                            'Daftar sebagai',
                            style: TextStyle(
                              color: ivoryColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _roleSelectorChip(
                                UserRole.buyer,
                                'Pembeli tiket',
                              ),
                              const SizedBox(width: 10),
                              _roleSelectorChip(
                                UserRole.partner,
                                'Penyelenggara',
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Nama lengkap',
                            style: TextStyle(
                              color: ivoryColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _nameController,
                            textInputAction: TextInputAction.next,
                            style: const TextStyle(color: ivoryColor),
                            decoration: const InputDecoration(
                              hintText: 'Masukkan nama lengkap',
                              prefixIcon: Icon(
                                Icons.person_outline,
                                size: 20,
                                color: mutedTextColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (registerRole == UserRole.partner) ...[
                            const Text(
                              'Nama organisasi / penyelenggara',
                              style: TextStyle(
                                color: ivoryColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _orgController,
                              textInputAction: TextInputAction.next,
                              style: const TextStyle(color: ivoryColor),
                              decoration: const InputDecoration(
                                hintText: 'Contoh: Nusantara Live',
                                prefixIcon: Icon(
                                  Icons.storefront_outlined,
                                  size: 20,
                                  color: mutedTextColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ],
                        const Text(
                          'Email',
                          style: TextStyle(
                            color: ivoryColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(color: ivoryColor),
                          decoration: const InputDecoration(
                            hintText: 'nama@email.com',
                            prefixIcon: Icon(
                              Icons.email_outlined,
                              size: 20,
                              color: mutedTextColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Password',
                              style: TextStyle(
                                color: ivoryColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (isLogin)
                              TextButton(
                                onPressed: _openResetPasswordDialog,
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  'Lupa password?',
                                  style: TextStyle(fontSize: 12.5),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _passwordController,
                          obscureText: obscurePassword,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => isLoading ? null : handleAuth(),
                          style: const TextStyle(color: ivoryColor),
                          decoration: InputDecoration(
                            hintText: 'Masukkan password',
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              size: 20,
                              color: mutedTextColor,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 20,
                                color: mutedTextColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : handleAuth,
                            child: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: backgroundColor,
                                    ),
                                  )
                                : Text(isLogin ? 'Masuk' : 'Daftar Akun'),
                          ),
                        ),
                        if (showResendVerification) ...[
                          const SizedBox(height: 12),
                          TextButton.icon(
                            onPressed: _resendVerificationEmail,
                            icon: const Icon(
                              Icons.mark_email_read_outlined,
                              size: 16,
                            ),
                            label: const Text('Kirim ulang email verifikasi'),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Akses Cepat Mode Demo',
                          style: TextStyle(
                            color: ivoryColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Coba alur lengkap 3 aktor langsung tanpa login.',
                          style: TextStyle(
                            color: mutedTextColor,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _enterDemoMode(UserRole.admin),
                                child: const Text('Admin'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    _enterDemoMode(UserRole.partner),
                                child: const Text('Partner'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _enterDemoMode(UserRole.buyer),
                                child: const Text('Buyer'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
