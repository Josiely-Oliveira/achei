import 'package:firebase_messaging/firebase_messaging.dart';

class NotificacaoPushService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<String?> inicializarEObterToken() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    try {
      return await _messaging.getToken();
    } catch (_) {
      return null;
    }
  }

  Stream<RemoteMessage> get onMessageReceived => FirebaseMessaging.onMessage;

  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;
}