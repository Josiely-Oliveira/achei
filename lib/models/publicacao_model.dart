import 'package:cloud_firestore/cloud_firestore.dart';

class PublicacaoModel {
  final String id;
  final String objetoId;
  final String usuarioId;
  final String tipo; // 'perdido' | 'encontrado'
  final DateTime dataOcorrencia;
  final String localAproximado;
  final double? latitude;
  final double? longitude;
  final DateTime criadoEm;

  PublicacaoModel({
    required this.id,
    required this.objetoId,
    required this.usuarioId,
    required this.tipo,
    required this.dataOcorrencia,
    required this.localAproximado,
    this.latitude,
    this.longitude,
    required this.criadoEm,
  });

  factory PublicacaoModel.fromMap(Map<String, dynamic> map, String id) {
    return PublicacaoModel(
      id: id,
      objetoId: map['objetoId'] ?? '',
      usuarioId: map['usuarioId'] ?? '',
      tipo: map['tipo'] ?? 'perdido',
      dataOcorrencia: map['dataOcorrencia'] is Timestamp
          ? (map['dataOcorrencia'] as Timestamp).toDate()
          : DateTime.now(),
      localAproximado: map['localAproximado'] ?? '',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      criadoEm: map['criadoEm'] is Timestamp
          ? (map['criadoEm'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'objetoId': objetoId,
      'usuarioId': usuarioId,
      'tipo': tipo,
      'dataOcorrencia': Timestamp.fromDate(dataOcorrencia),
      'localAproximado': localAproximado,
      'latitude': latitude,
      'longitude': longitude,
      'criadoEm': Timestamp.fromDate(criadoEm),
    };
  }
}