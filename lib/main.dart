import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
import 'config/supabase_config.dart';
import 'providers/auth_provider.dart';
import 'providers/kos_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/kos_repository.dart';
import 'screens/about_screen.dart';
import 'screens/kos_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final configError = SupabaseConfig.validate(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  if (configError != null) {
    runApp(_MissingConfigApp(message: configError));
    return;
  }

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.anonKey,
  );

  final client = Supabase.instance.client;
  runApp(
    KosFinderApp(
      kosRepository: SupabaseKosRepository(client),
      authRepository: SupabaseAuthRepository(client),
    ),
  );
}

class _GuestAuthRepository implements AuthRepository {
  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> get authStateChanges => const Stream.empty();

  @override
  Future<AuthUser> signIn({required String email, required String password}) {
    throw const AuthFailure('Auth belum dikonfigurasi.');
  }

  @override
  Future<AuthUser> signUp({required String email, required String password}) {
    throw const AuthFailure('Auth belum dikonfigurasi.');
  }

  @override
  Future<void> signOut() async {}
}

class KosFinderApp extends StatelessWidget {
  final KosRepository kosRepository;
  final AuthRepository? authRepository;

  const KosFinderApp({
    super.key,
    required this.kosRepository,
    this.authRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => KosProvider(kosRepository)),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository ?? _GuestAuthRepository()),
        ),
      ],
      child: MaterialApp(
        title: 'KosFinder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
          useMaterial3: true,
        ),
        home: const KosListScreen(),
      ),
    );
  }
}

class _MissingConfigApp extends StatelessWidget {
  final String message;

  const _MissingConfigApp({required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KosFinder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      home: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('KosFinder — Konfigurasi'),
            actions: [
              IconButton(
                icon: const Icon(Icons.info_outline),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  );
                },
              ),
            ],
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(message, textAlign: TextAlign.center),
            ),
          ),
        ),
      ),
    );
  }
}
