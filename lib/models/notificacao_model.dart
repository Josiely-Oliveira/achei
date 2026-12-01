import 'package:cloud_firestore/cloud_firestore.dart';

class NotificacaoModel {
  final String id;
  final String usuarioId; // destinatário
  final String remetenteId; // quem demonstrou interesse
  final String publicacaoId;
  final String mensagem;
  final String tipo;
  final bool visualizada;
  final DateTime criadoEm;

  NotificacaoModel({
    required this.id,
    required this.usuarioId,
    required this.remetenteId,
    required this.publicacaoId,
    required this.mensagem,
    required this.tipo,
    this.visualizada = false,
    required this.criadoEm,
  });

  factory NotificacaoModel.fromMap(Map<String, dynamic> map, String id) {
    return NotificacaoModel(
      id: id,
      usuarioId: map['usuarioId'] ?? '',
      remetenteId: map['remetenteId'] ?? '',
      publicacaoId: map['publicacaoId'] ?? '',
      mensagem: map['mensagem'] ?? '',
      tipo: map['tipo'] ?? 'interesse',
      visualizada: map['visualizada'] ?? false,
      criadoEm: map['criadoEm'] is Timestamp
          ? (map['criadoEm'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'usuarioId': usuarioId,
      'remetenteId': remetenteId,
      'publicacaoId': publicacaoId,
      'mensagem': mensagem,
      'tipo': tipo,
      'visualizada': visualizada,
      'criadoEm': Timestamp.fromDate(criadoEm),
    };
  }
}