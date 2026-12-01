import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/usuario_model.dart';
import '../services/auth_service.dart';
import '../services/notificacao_push_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final NotificacaoPushService _pushService;

  UsuarioModel? _usuarioAtual;
  bool _carregando = false;
  String? _erro;
  StreamSubscription<User?>? _authSub;

  AuthProvider({
    AuthService? authService,
    NotificacaoPushService? pushService,
  })  : _authService = authService ?? AuthService(),
        _pushService = pushService ?? NotificacaoPushService() {
    _authSub = _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  UsuarioModel? get usuarioAtual => _usuarioAtual;
  bool get estaAutenticado => _usuarioAtual != null;
  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _usuarioAtual = null;
      notifyListeners();
      return;
    }

    try {
      final perfil = await _authService.buscarUsuarioPorId(firebaseUser.uid);
      // No cadastro, o listener dispara antes do documento existir no Firestore.
      // Evita sobrescrever o usuário com null e derrubar a sessão.
      _usuarioAtual = perfil ??
          _usuarioAtual ??
          UsuarioModel(
            id: firebaseUser.uid,
            nome: firebaseUser.displayName ??
                (firebaseUser.email ?? '').split('@').first,
            email: firebaseUser.email ?? '',
            dataCadastro: DateTime.now(),
          );
      notifyListeners();

      final token = await _pushService.inicializarEObterToken();
      if (token != null) {
        await _authService.atualizarFcmToken(firebaseUser.uid, token);
      }
    } catch (e) {
      debugPrint('Erro ao carregar usuário autenticado: $e');
    }
    notifyListeners();
  }

  Future<bool> cadastrar({
    required String nome,
    required String email,
    required String password,
  }) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      final token = await _pushService.inicializarEObterToken();
      _usuarioAtual = await _authService.cadastrarUsuario(
        nome: nome,
        email: email,
        password: password,
        fcmToken: token,
      );
      return _usuarioAtual != null;
    } on FirebaseAuthException catch (e) {
      _erro = e.message ?? 'Erro ao cadastrar usuário.';
      return false;
    } catch (e) {
      _erro = 'Falha inesperada no cadastro: $e';
      return false;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      final token = await _pushService.inicializarEObterToken();
      _usuarioAtual = await _authService.login(
        email: email,
        password: password,
        fcmToken: token,
      );
      return _usuarioAtual != null;
    } on FirebaseAuthException catch (e) {
      _erro = e.message ?? 'E-mail ou senha inválidos.';
      return false;
    } catch (e) {
      _erro = 'Falha inesperada no login: $e';
      return false;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _usuarioAtual = null;
    notifyListeners();
  }

  void limparErro() {
    _erro = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}