import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';
import 'features/auth/login_page.dart';
import 'features/tasks/tasks_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupaConfig.supabaseUrl,
    anonKey: SupaConfig.supabaseAnonKey,
  );
  runApp(const ProviderScope(child: MyApp()));
}

final authStateProvider = StreamProvider<AuthState>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
});

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tareas + Supabase',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF3F5BF6),
        useMaterial3: true,
      ),
      home: authState.when(
        data: (_) {
          final session = Supabase.instance.client.auth.currentSession;
          return session == null ? const LoginPage() : const TasksPage();
        },
        loading:
            () => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
        error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      ),
    );
  }
}
