// lib/main.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'login_screen.dart';
import 'settings_screen.dart';
import 'add_report_screen.dart'; // Mahasiswa 2 file (pastikan ada)
import 'db_helper.dart';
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
    // Load session melalui authProvider (login_screen)
    await ref.read(authProvider.notifier).loadSession();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = ref.watch(authProvider);
    if (_isLoading) {
      return const MaterialApp(home: Scaffold(body: Center(child: CircularProgressIndicator())));
    }
    return MaterialApp(
      title: 'EcoPatrol',
      theme: ThemeData(primarySwatch: Colors.green),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => HomeSimple(),
        '/settings': (context) => const SettingsScreen(),
        '/add_report': (context) => AddReportScreen(), // mahasiswa 2
        '/dashboard': (context) => DashboardScreen(),
        '/detail': (context) => DetailReportScreen(),
        '/edit': (context) => EditReportScreen(),
      },
      home: userEmail == null ? const LoginScreen() : HomeSimple(),
    );
  }
}

/// Home sederhana: menampilkan tombol ke Add Report dan Settings
class HomeSimple extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('EcoPatrol - Dashboard')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Welcome, ${user ?? 'Guest'}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Tambah Laporan'),
              onPressed: () => Navigator.pushNamed(context, '/add_report'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.settings),
              label: const Text('Settings'),
              onPressed: () => Navigator.pushNamed(context, '/settings'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: Icon(Icons.dashboard),
              label: Text('Lihat Dashboard'),
              onPressed: () => Navigator.pushNamed(context, '/dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}
