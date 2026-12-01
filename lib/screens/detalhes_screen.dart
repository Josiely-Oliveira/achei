import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/publicacao_model.dart';
import '../providers/auth_provider.dart';
import '../providers/publicacoes_provider.dart';

class DetalhesScreen extends StatelessWidget {
  final PublicacaoModel publicacao;

  const DetalhesScreen({super.key, required this.publicacao});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pubProvider = context.watch<PublicacoesProvider>();
    final objeto = pubProvider.objetoDaPublicacao(publicacao.objetoId);
    final usuarioAtual = auth.usuarioAtual;
    final ehAutor =
        usuarioAtual != null && usuarioAtual.id == publicacao.usuarioId;
    final recuperado = objeto?.status == 'recuperado';

    return Scaffold(
      appBar: AppBar(
        title: Text(objeto?.titulo ?? 'Detalhes da publicação'),
        actions: [
          if (ehAutor)
            IconButton(
              tooltip: 'Excluir publicação',
              onPressed: () async {
                await pubProvider.excluirPublicacao(
                  publicacaoId: publicacao.id,
                  objetoId: publicacao.objetoId,
                );
                if (context.mounted) Navigator.pop(context);
              },
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (objeto?.fotoUrl != null && objeto!.fotoUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  objeto.fotoUrl!,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text('Tipo: ${publicacao.tipo.toUpperCase()}')),
                Chip(label: Text('Estado: ${objeto?.status ?? 'ativo'}')),
                if (objeto?.categoria.isNotEmpty == true)
                  Chip(label: Text(objeto!.categoria)),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              objeto?.titulo ?? 'Objeto',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(objeto?.descricao ?? 'Sem descrição.'),
            const Divider(height: 28),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.place_outlined),
              title: const Text('Local aproximado'),
              subtitle: Text(publicacao.localAproximado),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: const Text('Data da ocorrência'),
              subtitle: Text(
                '${publicacao.dataOcorrencia.day.toString().padLeft(2, '0')}/'
                '${publicacao.dataOcorrencia.month.toString().padLeft(2, '0')}/'
                '${publicacao.dataOcorrencia.year}',
              ),
            ),
            if (publicacao.latitude != null && publicacao.longitude != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.gps_fixed),
                title: const Text('Coordenadas GPS'),
                subtitle: Text(
                  '${publicacao.latitude!.toStringAsFixed(6)}, '
                  '${publicacao.longitude!.toStringAsFixed(6)}',
                ),
              ),
            const SizedBox(height: 20),
            if (!ehAutor && usuarioAtual != null)
              FilledButton.icon(
                onPressed: () async {
                  await pubProvider.demonstrarInteresse(
                    publicacao: publicacao,
                    remetenteId: usuarioAtual.id,
                    nomeRemetente: usuarioAtual.nome,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Interesse registrado e notificação enviada.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.volunteer_activism_outlined),
                label: const Text('Demonstrar interesse'),
              ),
            if (ehAutor && !recuperado) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  await pubProvider.marcarComoRecuperado(publicacao.objetoId);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Objeto marcado como recuperado.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Marcar como recuperado'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}