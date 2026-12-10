import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../models/apoiador_produto.dart';
import '../services/firebase_service.dart';

class ApoiadoresScreen extends StatefulWidget {
  const ApoiadoresScreen({super.key});

  @override
  State<ApoiadoresScreen> createState() => _ApoiadoresScreenState();
}

class _ApoiadoresScreenState extends State<ApoiadoresScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  List<String> _comercios = [];
  String? _comercioSelecionado;
  List<ApoiadorProduto> _produtosApoiador = [];
  bool _isLoading = false;

  final _novoComercioController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _carregarComercios();
  }

  Future<void> _carregarComercios() async {
    setState(() => _isLoading = true);
    final comercios = await _firebaseService.listarComercios();
    setState(() {
      _comercios = comercios;
      if (_comercios.isNotEmpty && _comercioSelecionado == null) {
        _comercioSelecionado = _comercios.first;
        _carregarProdutosComercio(_comercioSelecionado!);
      }
      _isLoading = false;
    });
  }

  Future<void> _carregarProdutosComercio(String comercio) async {
    setState(() => _isLoading = true);
    final prods = await _firebaseService.listarProdutosApoiador(comercio);
    setState(() {
      _produtosApoiador = prods;
      _isLoading = false;
    });
  }

  void _adicionarNovoComercioDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Adicionar Novo Comércio/Apoiador'),
        content: TextField(
          controller: _novoComercioController,
          decoration: const InputDecoration(labelText: 'Nome do Comércio (Ex: Supermercado BH)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              final nome = _novoComercioController.text.trim();
              if (nome.isNotEmpty) {
                Navigator.pop(ctx);
                _novoComercioController.clear();
                setState(() {
                  if (!_comercios.contains(nome)) {
                    _comercios.add(nome);
                  }
                  _comercioSelecionado = nome;
                  _produtosApoiador = [];
                });
              }
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  void _abrirFormularioProduto({ApoiadorProduto? produtoParaEditar}) {
    if (_comercioSelecionado == null) return;

    final cbController = TextEditingController(text: produtoParaEditar?.cb ?? '');
    final nomeController = TextEditingController(text: produtoParaEditar?.nome ?? '');
    final detalheController = TextEditingController(text: produtoParaEditar?.detalhe ?? '');
    final valorController = TextEditingController(text: produtoParaEditar?.valor ?? '');
    Uint8List? imageBytes;
    String? imageName;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(produtoParaEditar == null ? 'Adicionar Oferta no Comércio' : 'Editar Oferta'),
          content: SizedBox(
            width: 450,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: cbController,
                    decoration: const InputDecoration(labelText: 'Código de Barras'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nomeController,
                    decoration: const InputDecoration(labelText: 'Nome do Produto'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: detalheController,
                    decoration: const InputDecoration(labelText: 'Detalhe / Unidade (Ex: Lata 395g)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: valorController,
                    decoration: const InputDecoration(labelText: 'Valor / Preço (Ex: 5.99)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () async {
                      FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image);
                      if (result != null && result.files.single.bytes != null) {
                        setDialogState(() {
                          imageBytes = result.files.single.bytes;
                          imageName = result.files.single.name;
                        });
                      }
                    },
                    icon: const Icon(Icons.image),
                    label: Text(imageName ?? 'Selecionar Foto da Oferta'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () async {
                final cb = cbController.text.trim();
                final nome = nomeController.text.trim();
                final detalhe = detalheController.text.trim();
                final valor = valorController.text.trim();

                if (cb.isEmpty || nome.isEmpty || valor.isEmpty) {
                  return;
                }

                Navigator.pop(ctx);
                setState(() => _isLoading = true);

                final novoProd = ApoiadorProduto(
                  pushId: produtoParaEditar?.pushId ?? '',
                  comercio: _comercioSelecionado!,
                  cb: cb,
                  nome: nome,
                  detalhe: detalhe,
                  valor: valor,
                  foto: produtoParaEditar?.foto,
                );

                await _firebaseService.salvarProdutoApoiador(_comercioSelecionado!, novoProd, imageBytes: imageBytes);
                await _carregarProdutosComercio(_comercioSelecionado!);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  const Text('Comércio Selecionado:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 16),
                  DropdownButton<String>(
                    value: _comercioSelecionado,
                    hint: const Text('Selecione um comércio'),
                    items: _comercios.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _comercioSelecionado = val);
                        _carregarProdutosComercio(val);
                      }
                    },
                  ),
                  const SizedBox(width: 16),
                  OutlinedButton.icon(
                    onPressed: _adicionarNovoComercioDialog,
                    icon: const Icon(Icons.add_business),
                    label: const Text('Novo Comércio'),
                  ),
                  const Spacer(),
                  if (_comercioSelecionado != null)
                    FilledButton.icon(
                      onPressed: () => _abrirFormularioProduto(),
                      icon: const Icon(Icons.add),
                      label: const Text('Adicionar Oferta'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _comercioSelecionado == null
                        ? const Center(child: Text('Selecione ou crie um comércio acima.'))
                        : _produtosApoiador.isEmpty
                            ? const Center(child: Text('Nenhuma oferta cadastrada para este comércio.'))
                            : ListView.builder(
                                itemCount: _produtosApoiador.length,
                                itemBuilder: (context, index) {
                                  final p = _produtosApoiador[index];
                                  return ListTile(
                                    leading: p.foto != null && p.foto!.isNotEmpty
                                        ? Image.network(p.foto!, width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image))
                                        : const Icon(Icons.local_offer, size: 40),
                                    title: Text(p.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    subtitle: Text('CB: ${p.cb} | Detalhe: ${p.detalhe} | Preço: R\$ ${p.valor}'),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit, color: Colors.blue),
                                          onPressed: () => _abrirFormularioProduto(produtoParaEditar: p),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.red),
                                          onPressed: () async {
                                            await _firebaseService.excluirProdutoApoiador(_comercioSelecionado!, p.pushId);
                                            _carregarProdutosComercio(_comercioSelecionado!);
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
