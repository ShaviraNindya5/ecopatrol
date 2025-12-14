import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'login_screen.dart';
import 'settings_screen.dart';
import 'add_report_screen.dart';
import 'dashboard_screen.dart';
import 'detail_report_screen.dart';
import 'edit_report_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await ref.read(authProvider.notifier).loadSession();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = ref.watch(authProvider);

    if (_isLoading) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EcoPatrol',

      /// 🌿 TEMA GLOBAL (SAMA DENGAN DASHBOARD)
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF2ECC71),
        scaffoldBackgroundColor: const Color(0xFFF4FFF9),

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2ECC71),
          primary: const Color(0xFF2ECC71),
          secondary: const Color(0xFF1ABC9C),
        ),

        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Color(0xFF2ECC71),
          foregroundColor: Colors.white,
          elevation: 0,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF27AE60),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 14,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),

      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => HomeSimple(),
        '/settings': (context) => const SettingsScreen(),
        '/add_report': (context) => AddReportScreen(),
        '/dashboard': (context) => DashboardScreen(),
        '/detail': (context) => DetailReportScreen(),
        '/edit': (context) => EditReportScreen(),
      },

      home: userEmail == null ? const LoginScreen() : HomeSimple(),
    );
  }
}

class HomeSimple extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('EcoPatrol Dashboard'),
      ),

      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2ECC71),
              Color(0xFF27AE60),
              Color(0xFF1ABC9C),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// 👋 WELCOME
              Text(
                'Welcome, ${user ?? 'Guest'}',
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 28),

              /// ➕ TAMBAH LAPORAN (CARD PUTIH)
              _WhiteActionCard(
                icon: Icons.add,
                text: 'Tambah Laporan',
                onTap: () =>
                    Navigator.pushNamed(context, '/add_report'),
              ),

              const SizedBox(height: 14),

              /// 📊 DASHBOARD (CARD PUTIH)
              _WhiteActionCard(
                icon: Icons.dashboard,
                text: 'Lihat Dashboard',
                onTap: () =>
                    Navigator.pushNamed(context, '/dashboard'),
              ),

              const SizedBox(height: 14),

              /// ⚙️ SETTINGS (CARD PUTIH)
              _WhiteActionCard(
                icon: Icons.settings,
                text: 'Settings',
                onTap: () =>
                    Navigator.pushNamed(context, '/settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 🔲 CARD PUTIH REUSABLE
class _WhiteActionCard extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _WhiteActionCard({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 6,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          width: 260,
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: const Color(0xFF27AE60),
              ),
              const SizedBox(width: 10),
              Text(
                text,
                style: const TextStyle(
                  color: Color(0xFF2C3E50),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
