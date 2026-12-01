import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/publicacoes_provider.dart';
import 'detalhes_screen.dart';
import 'notificacoes_screen.dart';
import 'nova_publicacao_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final _buscaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().usuarioAtual?.id;
      context.read<PublicacoesProvider>().observarNotificacoesUsuario(uid);
    });
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pubProvider = context.watch<PublicacoesProvider>();
    final lista = pubProvider.publicacoes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ACHEI! — Feed'),
        actions: [
          IconButton(
            tooltip: 'Notificações',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificacoesScreen()),
              );
            },
            icon: Badge(
              isLabelVisible: pubProvider.naoVisualizadas > 0,
              label: Text('${pubProvider.naoVisualizadas}'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          IconButton(
            tooltip: 'Sair',
            onPressed: () => auth.logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _buscaController,
              onChanged: pubProvider.definirTermoBusca,
              decoration: InputDecoration(
                hintText: 'Pesquisar objeto, categoria ou local...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _buscaController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _buscaController.clear();
                          pubProvider.definirTermoBusca('');
                        },
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                _ChipFiltro(
                  rotulo: 'Todos',
                  ativo: pubProvider.filtroTipo == 'todos',
                  onTap: () => pubProvider.definirFiltroTipo('todos'),
                ),
                const SizedBox(width: 8),
                _ChipFiltro(
                  rotulo: 'Perdidos',
                  ativo: pubProvider.filtroTipo == 'perdido',
                  onTap: () => pubProvider.definirFiltroTipo('perdido'),
                ),
                const SizedBox(width: 8),
                _ChipFiltro(
                  rotulo: 'Encontrados',
                  ativo: pubProvider.filtroTipo == 'encontrado',
                  onTap: () => pubProvider.definirFiltroTipo('encontrado'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: lista.isEmpty
                ? const Center(
                    child: Text('Nenhuma publicação encontrada.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: lista.length,
                    itemBuilder: (context, index) {
                      final pub = lista[index];
                      final objeto = pubProvider.objetoDaPublicacao(pub.objetoId);
                      final recuperado = objeto?.status == 'recuperado';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: objeto?.fotoUrl != null &&
                                  objeto!.fotoUrl!.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    objeto.fotoUrl!,
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.inventory_2_outlined),
                                  ),
                                )
                              : const CircleAvatar(
                                  child: Icon(Icons.inventory_2_outlined),
                                ),
                          title: Text(
                            objeto?.titulo ?? 'Objeto sem título',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              decoration: recuperado
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Text(
                            '${pub.tipo.toUpperCase()} • ${pub.localAproximado}'
                            '${recuperado ? ' • RECUPERADO' : ''}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetalhesScreen(publicacao: pub),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const NovaPublicacaoScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Publicar'),
      ),
    );
  }
}

class _ChipFiltro extends StatelessWidget {
  final String rotulo;
  final bool ativo;
  final VoidCallback onTap;

  const _ChipFiltro({
    required this.rotulo,
    required this.ativo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(rotulo),
      selected: ativo,
      onSelected: (_) => onTap(),
    );
  }
}