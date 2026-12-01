import 'package:cloud_firestore/cloud_firestore.dart';

class ObjetoModel {
  final String id;
  final String titulo;
  final String descricao;
  final String categoria;
  final String? fotoUrl;
  final String status; // 'ativo' | 'recuperado'
  final DateTime criadoEm;
  final DateTime atualizadoEm;

  ObjetoModel({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.categoria,
    this.fotoUrl,
    this.status = 'ativo',
    required this.criadoEm,
    required this.atualizadoEm,
  });

  factory ObjetoModel.fromMap(Map<String, dynamic> map, String id) {
    return ObjetoModel(
      id: id,
      titulo: map['titulo'] ?? '',
      descricao: map['descricao'] ?? '',
      categoria: map['categoria'] ?? '',
      fotoUrl: map['fotoUrl'],
      status: map['status'] ?? 'ativo',
      criadoEm: map['criadoEm'] is Timestamp
          ? (map['criadoEm'] as Timestamp).toDate()
          : DateTime.now(),
      atualizadoEm: map['atualizadoEm'] is Timestamp
          ? (map['atualizadoEm'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'descricao': descricao,
      'categoria': categoria,
      'fotoUrl': fotoUrl,
      'status': status,
      'criadoEm': Timestamp.fromDate(criadoEm),
      'atualizadoEm': Timestamp.fromDate(atualizadoEm),
    };
  }
}