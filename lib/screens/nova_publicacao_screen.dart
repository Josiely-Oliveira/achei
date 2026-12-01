import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/publicacoes_provider.dart';
import '../services/localizacao_service.dart';
import '../services/midia_service.dart';

class NovaPublicacaoScreen extends StatefulWidget {
  const NovaPublicacaoScreen({super.key});

  @override
  State<NovaPublicacaoScreen> createState() => _NovaPublicacaoScreenState();
}

class _NovaPublicacaoScreenState extends State<NovaPublicacaoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _categoriaController = TextEditingController();
  final _localController = TextEditingController();

  final _midiaService = MidiaService();
  final _localizacaoService = LocalizacaoService();

  String _tipo = 'perdido';
  DateTime _dataOcorrencia = DateTime.now();
  File? _fotoSelecionada;
  double? _latitude;
  double? _longitude;
  bool _buscandoGps = false;

  @override
  void dispose() {
    _tituloController.dispose();
    _descricaoController.dispose();
    _categoriaController.dispose();
    _localController.dispose();
    super.dispose();
  }

  Future<void> _escolherFoto(ImageSource origem) async {
    final arquivo = await _midiaService.selecionarFoto(origem: origem);
    if (arquivo != null && mounted) {
      setState(() => _fotoSelecionada = arquivo);
    }
  }

  Future<void> _capturarLocalizacao() async {
    setState(() => _buscandoGps = true);
    final pos = await _localizacaoService.obterLocalizacaoAtual();
    if (!mounted) return;
    setState(() {
      _buscandoGps = false;
      if (pos != null) {
        _latitude = pos.latitude;
        _longitude = pos.longitude;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          pos != null
              ? 'Localização obtida (${pos.latitude.toStringAsFixed(5)},${pos.longitude.toStringAsFixed(5)})'
              : 'Não foi possível obter a localização GPS.',
        ),
      ),
    );
  }

  Future<void> _escolherData() async {
    final selecionada = await showDatePicker(
      context: context,
      initialDate: _dataOcorrencia,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (selecionada != null && mounted) {
      setState(() => _dataOcorrencia = selecionada);
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final uid = context.read<AuthProvider>().usuarioAtual?.id;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sessão inválida. Faça login novamente.')),
      );
      return;
    }

    final provider = context.read<PublicacoesProvider>();
    final ok = await provider.criarPublicacao(
      usuarioId: uid,
      tipo: _tipo,
      titulo: _tituloController.text,
      descricao: _descricaoController.text,
      categoria: _categoriaController.text,
      dataOcorrencia: _dataOcorrencia,
      localAproximado: _localController.text,
      latitude: _latitude,
      longitude: _longitude,
      fotoArquivo: _fotoSelecionada,
    );

    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else if (provider.erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.erro!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final salvando = context.watch<PublicacoesProvider>().salvando;

    return Scaffold(
      appBar: AppBar(title: const Text('Nova publicação')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'perdido',
                    label: Text('Perdido'),
                    icon: Icon(Icons.help_outline),
                  ),
                  ButtonSegment(
                    value: 'encontrado',
                    label: Text('Encontrado'),
                    icon: Icon(Icons.check_circle_outline),
                  ),
                ],
                selected: {_tipo},
                onSelectionChanged: (selecao) {
                  setState(() => _tipo = selecao.first);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título do objeto',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Informe um título.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoriaController,
                decoration: const InputDecoration(
                  labelText: 'Categoria (ex.: Eletrônicos, Documentos, Chaves)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Informe a categoria.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descricaoController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descrição e detalhes',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Informe uma descrição.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _localController,
                decoration: const InputDecoration(
                  labelText: 'Local aproximado no campus',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Informe o local aproximado.'
                    : null,
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Data da ocorrência'),
                subtitle: Text(
                  '${_dataOcorrencia.day.toString().padLeft(2, '0')}/'
                  '${_dataOcorrencia.month.toString().padLeft(2, '0')}/'
                  '${_dataOcorrencia.year}',
                ),
                trailing: TextButton(
                  onPressed: _escolherData,
                  child: const Text('Alterar'),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _buscandoGps ? null : _capturarLocalizacao,
                icon: _buscandoGps
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
                label: Text(
                  _latitude != null && _longitude != null
                      ? 'GPS fixado: ${_latitude!.toStringAsFixed(4)},${_longitude!.toStringAsFixed(4)}'
                      : 'Capturar localização GPS atual',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _escolherFoto(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Câmera'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _escolherFoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Galeria'),
                    ),
                  ),
                ],
              ),
              if (_fotoSelecionada != null) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    _fotoSelecionada!,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: salvando ? null : _salvar,
                child: salvando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Publicar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}