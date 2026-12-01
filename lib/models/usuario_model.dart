import 'package:cloud_firestore/cloud_firestore.dart';

class UsuarioModel {
  final String id;
  final String nome;
  final String email;
  final DateTime dataCadastro;
  final bool ativo;
  final String? fcmToken;

  UsuarioModel({
    required this.id,
    required this.nome,
    required this.email,
    required this.dataCadastro,
    this.ativo = true,
    this.fcmToken,
  });

  factory UsuarioModel.fromMap(Map<String, dynamic> map, String id) {
    final timestamp = map['dataCadastro'];
    return UsuarioModel(
      id: id,
      nome: map['nome'] ?? '',
      email: map['email'] ?? '',
      dataCadastro: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
      ativo: map['ativo'] ?? true,
      fcmToken: map['fcmToken'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'email': email,
      'dataCadastro': Timestamp.fromDate(dataCadastro),
      'ativo': ativo,
      'fcmToken': fcmToken,
    };
  }
}