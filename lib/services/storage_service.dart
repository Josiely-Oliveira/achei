import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadFotoObjeto({
    required File arquivo,
    required String usuarioId,
  }) async {
    final nomeArquivo =
        'objetos/$usuarioId/${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child(nomeArquivo);
    final task = await ref.putFile(arquivo);
    return await task.ref.getDownloadURL();
  }
}