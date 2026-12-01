import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/publicacoes_provider.dart';

class NotificacoesScreen extends StatelessWidget {
  const NotificacoesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PublicacoesProvider>();
    final notificacoes = provider.notificacoes;

    return Scaffold(
      appBar: AppBar(title: const Text('Notificações')),
      body: notificacoes.isEmpty
          ? const Center(child: Text('Nenhuma notificação por enquanto.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notificacoes.length,
              itemBuilder: (context, index) {
                final notif = notificacoes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Icon(
                      notif.visualizada
                          ? Icons.notifications_none
                          : Icons.notifications_active,
                    ),
                    title: Text(
                      notif.mensagem,
                      style: TextStyle(
                        fontWeight: notif.visualizada
                            ? FontWeight.normal
                            : FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${notif.criadoEm.day.toString().padLeft(2, '0')}/'
                      '${notif.criadoEm.month.toString().padLeft(2, '0')}/'
                      '${notif.criadoEm.year}',
                    ),
                    onTap: notif.visualizada
                        ? null
                        : () => provider.marcarNotificacaoLida(notif.id),
                  ),
                );
              },
            ),
    );
  }
}