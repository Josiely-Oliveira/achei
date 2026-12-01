import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/usuario_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UsuarioModel?> cadastrarUsuario({
    required String nome,
    required String email,
    required String password,
    String? fcmToken,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user == null) return null;

    await user.updateDisplayName(nome.trim());

    final usuario = UsuarioModel(
      id: user.uid,
      nome: nome.trim(),
      email: email.trim(),
      dataCadastro: DateTime.now(),
      ativo: true,
      fcmToken: fcmToken,
    );

    await _firestore.collection('usuarios').doc(user.uid).set(usuario.toMap());
    return usuario;
  }

  Future<UsuarioModel?> login({
    required String email,
    required String password,
    String? fcmToken,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user == null) return null;

    final docRef = _firestore.collection('usuarios').doc(user.uid);
    final doc = await docRef.get();

    if (doc.exists && doc.data() != null) {
      if (fcmToken != null) {
        await docRef.update({'fcmToken': fcmToken});
      }
      final atualizado = await docRef.get();
      return UsuarioModel.fromMap(atualizado.data()!, atualizado.id);
    }

    final novoPerfil = UsuarioModel(
      id: user.uid,
      nome: user.displayName ?? email.split('@').first,
      email: user.email ?? email.trim(),
      dataCadastro: DateTime.now(),
      ativo: true,
      fcmToken: fcmToken,
    );
    await docRef.set(novoPerfil.toMap());
    return novoPerfil;
  }

  Future<void> atualizarFcmToken(String uid, String? token) async {
    if (token == null) return;
    await _firestore.collection('usuarios').doc(uid).update({'fcmToken': token});
  }

  Future<UsuarioModel?> buscarUsuarioPorId(String uid) async {
    final doc = await _firestore.collection('usuarios').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UsuarioModel.fromMap(doc.data()!, doc.id);
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}