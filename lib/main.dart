import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'constants/app_colors.dart';
import 'models/app_models.dart';
import 'pages/admin/admin_dashboard_page.dart';
import 'pages/home_page.dart';
import 'pages/partner/partner_dashboard_page.dart';
import 'services/app_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  runApp(const EventTicketApp());
}

class EventTicketApp extends StatelessWidget {
  const EventTicketApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData.dark(useMaterial3: true);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ATVENT — Tiket Event',
      theme: baseTheme.copyWith(
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: const ColorScheme.dark(
          primary: goldColor,
          onPrimary: backgroundColor,
          secondary: goldColor,
          onSecondary: backgroundColor,
          surface: surfaceColor,
          onSurface: ivoryColor,
          error: dangerColor,
          onError: ivoryColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: backgroundColor,
          foregroundColor: ivoryColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: ivoryColor,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: borderColor,
          thickness: 1,
          space: 1,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surfaceColor,
          labelStyle: const TextStyle(color: mutedTextColor, fontSize: 14),
          hintStyle: const TextStyle(color: subtleTextColor, fontSize: 14),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: goldColor, width: 1.3),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: dangerColor),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: dangerColor, width: 1.3),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: goldColor,
            foregroundColor: backgroundColor,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              letterSpacing: 0.2,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: ivoryColor,
            side: const BorderSide(color: borderColor),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: goldColor,
            textStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: surfaceElevatedColor,
          contentTextStyle: const TextStyle(color: ivoryColor, fontSize: 13),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: borderColor),
          ),
        ),
      ),
      home: const _SplashGate(),
    );
  }
}

class _SplashGate extends StatefulWidget {
  const _SplashGate();

  @override
  State<_SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<_SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scaleAnim = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
    AppRepository.instance.initializePublicCatalog();

    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() => _done = true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: _done
          ? const AuthGate(key: ValueKey('auth-gate'))
          : Scaffold(
              key: const ValueKey('splash'),
              backgroundColor: backgroundColor,
              body: Center(
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: ScaleTransition(
                    scale: _scaleAnim,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: goldColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: goldColor.withValues(alpha: 0.5),
                            ),
                          ),
                          child: const Icon(
                            Icons.confirmation_number_outlined,
                            color: goldColor,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'ATVENT',
                          style: TextStyle(
                            color: ivoryColor,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: 140,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: const LinearProgressIndicator(
                              minHeight: 3,
                              backgroundColor: surfaceColor,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(goldColor),
                            ),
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

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _recoveryDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppRepository.instance.initializePublicCatalog();
    });
  }

  void _showNewPasswordDialog() {
    if (_recoveryDialogOpen) return;
    _recoveryDialogOpen = true;

    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    var saving = false;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: borderColor),
          ),
          title: const Text(
            'Buat Password Baru',
            style: TextStyle(color: ivoryColor, fontWeight: FontWeight.w600),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Masukkan password baru untuk akun ATVENT kamu.',
                style: TextStyle(color: mutedTextColor, fontSize: 13),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: newPassCtrl,
                obscureText: true,
                style: const TextStyle(color: ivoryColor),
                decoration: const InputDecoration(labelText: 'Password Baru'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmPassCtrl,
                obscureText: true,
                style: const TextStyle(color: ivoryColor),
                decoration: const InputDecoration(
                  labelText: 'Konfirmasi Password',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving
                  ? null
                  : () {
                      Navigator.pop(dialogCtx);
                    },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      final pass = newPassCtrl.text;
                      if (pass.length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Password minimal 6 karakter.'),
                          ),
                        );
                        return;
                      }
                      if (pass != confirmPassCtrl.text) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Konfirmasi password tidak cocok.'),
                          ),
                        );
                        return;
                      }

                      setDialogState(() => saving = true);
                      try {
                        await Supabase.instance.client.auth.updateUser(
                          UserAttributes(password: pass),
                        );
                        if (!mounted) return;
                        if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Password berhasil diperbarui.'),
                          ),
                        );
                      } catch (e) {
                        if (!mounted) return;
                        setDialogState(() => saving = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Gagal mengubah password: $e'),
                          ),
                        );
                      }
                    },
              child: Text(saving ? 'Menyimpan...' : 'Simpan Password'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      _recoveryDialogOpen = false;
      newPassCtrl.dispose();
      confirmPassCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final repo = AppRepository.instance;

    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      initialData: AuthState(
        AuthChangeEvent.initialSession,
        supabase.auth.currentSession,
      ),
      builder: (context, snapshot) {
        if (snapshot.data?.event == AuthChangeEvent.passwordRecovery) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _showNewPasswordDialog();
          });
        }

        final session = snapshot.data?.session;

        return AnimatedBuilder(
          animation: repo,
          builder: (context, _) {
            // Tampilan awal selalu mengarah ke Dashboard Utama (HomePage)
            // meskipun belum login; jika login/demo sebagai Admin/Partner,
            // langsung diarahkan ke portal masing-masing.
            if (session == null && repo.demoRoleOverride == null) {
              return const HomePage(key: ValueKey('guest-home'));
            }

            return _RoleRouter(
              key: ValueKey('router-${session?.user.id ?? "demo"}'),
              hasSession: session != null,
            );
          },
        );
      },
    );
  }
}

class _RoleRouter extends StatefulWidget {
  final bool hasSession;

  const _RoleRouter({super.key, required this.hasSession});

  @override
  State<_RoleRouter> createState() => _RoleRouterState();
}

class _RoleRouterState extends State<_RoleRouter> {
  @override
  void initState() {
    super.initState();
    final repo = AppRepository.instance;
    if (widget.hasSession && !repo.isInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        repo.initializeForSession();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppRepository.instance;

    return AnimatedBuilder(
      animation: repo,
      builder: (context, _) {
        if (widget.hasSession && !repo.isInitialized && repo.isSyncing) {
          return const Scaffold(
            backgroundColor: backgroundColor,
            body: Center(
              child: CircularProgressIndicator(color: goldColor),
            ),
          );
        }

        switch (repo.activeRole) {
          case UserRole.admin:
            return const AdminDashboardPage(key: ValueKey('admin-portal'));
          case UserRole.partner:
            return const PartnerDashboardPage(key: ValueKey('partner-portal'));
          case UserRole.buyer:
            return const HomePage(key: ValueKey('buyer-portal'));
        }
      },
    );
  }
}
