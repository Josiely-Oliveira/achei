import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notificacao_model.dart';
import '../models/objeto_model.dart';
import '../models/publicacao_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _objetosRef =>
      _db.collection('objetos');
  CollectionReference<Map<String, dynamic>> get _publicacoesRef =>
      _db.collection('publicacoes');
  CollectionReference<Map<String, dynamic>> get _notificacoesRef =>
      _db.collection('notificacoes');

  /// Cria um objeto e sua publicação vinculada no Firestore.
  Future<String> criarPublicacaoCompleta({
    required ObjetoModel objeto,
    required PublicacaoModel publicacao,
  }) async {
    final objetoDoc = _objetosRef.doc();
    final publicacaoDoc = _publicacoesRef.doc();

    final agora = DateTime.now();
    final objetoComId = ObjetoModel(
      id: objetoDoc.id,
      titulo: objeto.titulo,
      descricao: objeto.descricao,
      categoria: objeto.categoria,
      fotoUrl: objeto.fotoUrl,
      status: objeto.status,
      criadoEm: agora,
      atualizadoEm: agora,
    );

    final publicacaoComId = PublicacaoModel(
      id: publicacaoDoc.id,
      objetoId: objetoDoc.id,
      usuarioId: publicacao.usuarioId,
      tipo: publicacao.tipo,
      dataOcorrencia: publicacao.dataOcorrencia,
      localAproximado: publicacao.localAproximado,
      latitude: publicacao.latitude,
      longitude: publicacao.longitude,
      criadoEm: agora,
    );

    final batch = _db.batch();
    batch.set(objetoDoc, objetoComId.toMap());
    batch.set(publicacaoDoc, publicacaoComId.toMap());
    await batch.commit();

    return publicacaoDoc.id;
  }

  Stream<List<PublicacaoModel>> streamPublicacoes() {
    return _publicacoesRef
        .orderBy('criadoEm', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PublicacaoModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<ObjetoModel>> streamObjetos() {
    return _objetosRef.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => ObjetoModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  Future<ObjetoModel?> buscarObjetoPorId(String objetoId) async {
    final doc = await _objetosRef.doc(objetoId).get();
    if (!doc.exists || doc.data() == null) return null;
    return ObjetoModel.fromMap(doc.data()!, doc.id);
  }

  Future<void> atualizarObjeto(ObjetoModel objeto) async {
    await _objetosRef.doc(objeto.id).update({
      'titulo': objeto.titulo,
      'descricao': objeto.descricao,
      'categoria': objeto.categoria,
      'fotoUrl': objeto.fotoUrl,
      'status': objeto.status,
      'atualizadoEm': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> marcarObjetoComoRecuperado(String objetoId) async {
    await _objetosRef.doc(objetoId).update({
      'status': 'recuperado',
      'atualizadoEm': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> atualizarPublicacao(PublicacaoModel publicacao) async {
    await _publicacoesRef.doc(publicacao.id).update(publicacao.toMap());
  }

  Future<void> excluirPublicacaoEObjeto({
    required String publicacaoId,
    required String objetoId,
  }) async {
    final batch = _db.batch();
    batch.delete(_publicacoesRef.doc(publicacaoId));
    batch.delete(_objetosRef.doc(objetoId));
    await batch.commit();
  }

  Future<void> criarNotificacao(NotificacaoModel notificacao) async {
    final doc = _notificacoesRef.doc();
    final nova = NotificacaoModel(
      id: doc.id,
      usuarioId: notificacao.usuarioId,
      remetenteId: notificacao.remetenteId,
      publicacaoId: notificacao.publicacaoId,
      mensagem: notificacao.mensagem,
      tipo: notificacao.tipo,
      visualizada: false,
      criadoEm: DateTime.now(),
    );
    await doc.set(nova.toMap());
  }

  Stream<List<NotificacaoModel>> streamNotificacoesUsuario(String usuarioId) {
    return _notificacoesRef
        .where('usuarioId', isEqualTo: usuarioId)
        .orderBy('criadoEm', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NotificacaoModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> marcarNotificacaoVisualizada(String notificacaoId) async {
    await _notificacoesRef.doc(notificacaoId).update({'visualizada': true});
  }
}