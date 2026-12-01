import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/publicacoes_provider.dart';
import 'screens/feed_screen.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyCkEmiP5cfiDaD1jkNhaY90UGUo-zhTtio',
      appId: '1:796722791854:android:e96e9d12cacdc7fa1b743f',
      messagingSenderId: '796722791854',
      projectId: 'achei-ifsp',
      storageBucket: 'achei-ifsp.firebasestorage.app',
    ),
  );
  runApp(const AcheiApp());
}

class AcheiApp extends StatelessWidget {
  const AcheiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PublicacoesProvider()),
      ],
      child: MaterialApp(
        title: 'ACHEI! - Achados e Perdidos IFSP',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
          useMaterial3: true,
        ),
        home: const _RotaInicial(),
      ),
    );
  }
}

class _RotaInicial extends StatelessWidget {
  const _RotaInicial();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.estaAutenticado) {
      return const FeedScreen();
    }
    return const LoginScreen();
  }
}
