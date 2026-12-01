import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/notificacao_model.dart';
import '../models/objeto_model.dart';
import '../models/publicacao_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class PublicacoesProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;
  final StorageService _storageService;

  List<PublicacaoModel> _publicacoes = [];
  Map<String, ObjetoModel> _objetosPorId = {};
  List<NotificacaoModel> _notificacoes = [];

  String _filtroTipo = 'todos'; // 'todos' | 'perdido' | 'encontrado'
  String _termoBusca = '';
  bool _salvando = false;
  String? _erro;

  StreamSubscription<List<PublicacaoModel>>? _pubSub;
  StreamSubscription<List<ObjetoModel>>? _objSub;
  StreamSubscription<List<NotificacaoModel>>? _notifSub;

  PublicacoesProvider({
    FirestoreService? firestoreService,
    StorageService? storageService,
  })  : _firestoreService = firestoreService ?? FirestoreService(),
        _storageService = storageService ?? StorageService() {
    _iniciarStreams();
  }

  List<PublicacaoModel> get publicacoes {
    return _publicacoes.where((pub) {
      final correspondeTipo = _filtroTipo == 'todos' || pub.tipo == _filtroTipo;
      if (!correspondeTipo) return false;

      if (_termoBusca.trim().isEmpty) return true;
      final termo = _termoBusca.toLowerCase().trim();
      final objeto = _objetosPorId[pub.objetoId];
      final titulo = objeto?.titulo.toLowerCase() ?? '';
      final descricao = objeto?.descricao.toLowerCase() ?? '';
      final categoria = objeto?.categoria.toLowerCase() ?? '';
      final local = pub.localAproximado.toLowerCase();

      return titulo.contains(termo) ||
          descricao.contains(termo) ||
          categoria.contains(termo) ||
          local.contains(termo);
    }).toList();
  }

  ObjetoModel? objetoDaPublicacao(String objetoId) => _objetosPorId[objetoId];
  List<NotificacaoModel> get notificacoes => _notificacoes;
  int get naoVisualizadas =>
      _notificacoes.where((n) => !n.visualizada).length;
  String get filtroTipo => _filtroTipo;
  bool get salvando => _salvando;
  String? get erro => _erro;

  void _iniciarStreams() {
    _pubSub = _firestoreService.streamPublicacoes().listen((lista) {
      _publicacoes = lista;
      notifyListeners();
    });

    _objSub = _firestoreService.streamObjetos().listen((lista) {
      _objetosPorId = {for (final obj in lista) obj.id: obj};
      notifyListeners();
    });
  }

  void observarNotificacoesUsuario(String? usuarioId) {
    _notifSub?.cancel();
    if (usuarioId == null) {
      _notificacoes = [];
      notifyListeners();
      return;
    }

    _notifSub = _firestoreService
        .streamNotificacoesUsuario(usuarioId)
        .listen((lista) {
      _notificacoes = lista;
      notifyListeners();
    });
  }

  void definirFiltroTipo(String tipo) {
    _filtroTipo = tipo;
    notifyListeners();
  }

  void definirTermoBusca(String termo) {
    _termoBusca = termo;
    notifyListeners();
  }

  Future<bool> criarPublicacao({
    required String usuarioId,
    required String tipo,
    required String titulo,
    required String descricao,
    required String categoria,
    required DateTime dataOcorrencia,
    required String localAproximado,
    double? latitude,
    double? longitude,
    File? fotoArquivo,
  }) async {
    _salvando = true;
    _erro = null;
    notifyListeners();

    try {
      String? fotoUrl;
      if (fotoArquivo != null) {
        fotoUrl = await _storageService.uploadFotoObjeto(
          arquivo: fotoArquivo,
          usuarioId: usuarioId,
        );
      }

      final agora = DateTime.now();
      final objeto = ObjetoModel(
        id: '',
        titulo: titulo.trim(),
        descricao: descricao.trim(),
        categoria: categoria.trim(),
        fotoUrl: fotoUrl,
        status: 'ativo',
        criadoEm: agora,
        atualizadoEm: agora,
      );

      final publicacao = PublicacaoModel(
        id: '',
        objetoId: '',
        usuarioId: usuarioId,
        tipo: tipo,
        dataOcorrencia: dataOcorrencia,
        localAproximado: localAproximado.trim(),
        latitude: latitude,
        longitude: longitude,
        criadoEm: agora,
      );

      await _firestoreService.criarPublicacaoCompleta(
        objeto: objeto,
        publicacao: publicacao,
      );
      return true;
    } catch (e) {
      _erro = 'Erro ao salvar publicação: $e';
      return false;
    } finally {
      _salvando = false;
      notifyListeners();
    }
  }

  Future<void> marcarComoRecuperado(String objetoId) async {
    await _firestoreService.marcarObjetoComoRecuperado(objetoId);
  }

  Future<void> excluirPublicacao({
    required String publicacaoId,
    required String objetoId,
  }) async {
    await _firestoreService.excluirPublicacaoEObjeto(
      publicacaoId: publicacaoId,
      objetoId: objetoId,
    );
  }

  Future<void> demonstrarInteresse({
    required PublicacaoModel publicacao,
    required String remetenteId,
    required String nomeRemetente,
  }) async {
    if (publicacao.usuarioId == remetenteId) return;

    final tituloObjeto = _objetosPorId[publicacao.objetoId]?.titulo ?? 'objeto';
    final notificacao = NotificacaoModel(
      id: '',
      usuarioId: publicacao.usuarioId,
      remetenteId: remetenteId,
      publicacaoId: publicacao.id,
      mensagem: '$nomeRemetente demonstrou interesse na publicação de "$tituloObjeto".',
      tipo: 'interesse',
      visualizada: false,
      criadoEm: DateTime.now(),
    );

    await _firestoreService.criarNotificacao(notificacao);
  }

  Future<void> marcarNotificacaoLida(String notificacaoId) async {
    await _firestoreService.marcarNotificacaoVisualizada(notificacaoId);
  }

  @override
  void dispose() {
    _pubSub?.cancel();
    _objSub?.cancel();
    _notifSub?.cancel();
    super.dispose();
  }
}