import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class MidiaService {
  final ImagePicker _picker = ImagePicker();

  Future<File?> selecionarFoto({required ImageSource origem}) async {
    final permissao = origem == ImageSource.camera
        ? Permission.camera
        : Permission.photos;

    var status = await permissao.status;
    if (!status.isGranted) {
      status = await permissao.request();
    }

    // Em algumas versões do Android, a galeria abre via picker nativo mesmo sem READ_MEDIA_IMAGES explícito;
    // se for câmera e estiver permanentemente negada, orienta abrir ajustes.
    if (origem == ImageSource.camera && status.isPermanentlyDenied) {
      await openAppSettings();
      return null;
    }

    final XFile? imagem = await _picker.pickImage(
      source: origem,
      imageQuality: 75,
      maxWidth: 1280,
    );

    if (imagem == null) return null;
    return File(imagem.path);
  }
}