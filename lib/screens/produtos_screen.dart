import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';
import '../models/produto.dart';
import '../services/firebase_service.dart';
import '../providers/app_provider.dart';

class ProdutosScreen extends StatefulWidget {
  const ProdutosScreen({super.key});

  @override
  State<ProdutosScreen> createState() => _ProdutosScreenState();
}

class _ProdutosScreenState extends State<ProdutosScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final DatabaseReference _produtosRef = FirebaseDatabase.instance.ref('produtos');

  final _cbController = TextEditingController();
  final _nomeController = TextEditingController();
  final _buscaController = TextEditingController();

  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  bool _isSaving = false;
  String _filtroBusca = '';
  final FocusNode _cbFocusNode = FocusNode();

  // Cache local para verificação em tempo real de código de barras existente
  final Map<String, Produto> _catalogoProdutos = {};
  String? _avisoExistente;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      if (appProvider.prefilledBarcode != null) {
        _cbController.text = appProvider.prefilledBarcode!;
        _verificarCodigoExistente(appProvider.prefilledBarcode!);
        appProvider.clearPrefilledBarcode();
        FocusScope.of(context).nextFocus();
      } else {
        _cbFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _cbController.dispose();
    _nomeController.dispose();
    _buscaController.dispose();
    _cbFocusNode.dispose();
    super.dispose();
  }

  void _verificarCodigoExistente(String cb) {
    final cbTrim = cb.trim();
    if (_catalogoProdutos.containsKey(cbTrim)) {
      final p = _catalogoProdutos[cbTrim]!;
      _nomeController.text = p.nome;
      setState(() {
        _avisoExistente = '⚠️ Este código já existe! Editando: "${p.nome}"';
      });
    } else {
      setState(() {
        _avisoExistente = null;
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );
      if (result != null && result.files.single.bytes != null) {
        setState(() {
          _selectedImageBytes = result.files.single.bytes;
          _selectedImageName = result.files.single.name;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao selecionar imagem: $e')),
      );
    }
  }

  Future<void> _salvar() async {
    final cb = _cbController.text.trim();
    final nome = _nomeController.text.trim();

    if (cb.isEmpty || nome.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha o Código de Barras e o Nome do Produto!')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _firebaseService.salvarProduto(cb, nome, imageBytes: _selectedImageBytes);
      _cbController.clear();
      _nomeController.clear();
      setState(() {
        _selectedImageBytes = null;
        _selectedImageName = null;
        _avisoExistente = null;
      });
      _cbFocusNode.requestFocus();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produto salvo com sucesso!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _preencherParaEdicao(Produto produto) {
    _cbController.text = produto.codigoBarras;
    _nomeController.text = produto.nome;
    _selectedImageBytes = null;
    _selectedImageName = null;
    _verificarCodigoExistente(produto.codigoBarras);
    _cbFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // StreamBuilder invisível ou de escuta para atualizar o cache local do catálogo
          StreamBuilder<DatabaseEvent>(
            stream: _produtosRef.onValue,
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
                final dataMap = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                _catalogoProdutos.clear();
                dataMap.forEach((key, value) {
                  _catalogoProdutos[key.toString()] = Produto.fromMap(key.toString(), value);
                });
              }
              return const SizedBox.shrink();
            },
          ),
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cadastro / Edição Global de Produtos',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _cbController,
                          focusNode: _cbFocusNode,
                          decoration: InputDecoration(
                            labelText: 'Código de Barras (EAN)',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.qr_code),
                            helperText: _avisoExistente,
                            helperStyle: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold),
                          ),
                          onChanged: (val) => _verificarCodigoExistente(val),
                          onSubmitted: (_) => FocusScope.of(context).nextFocus(),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _nomeController,
                          decoration: const InputDecoration(
                            labelText: 'Nome do Produto (Ex: Leite Condensado 395g)',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.shopping_bag),
                          ),
                          onSubmitted: (_) => _salvar(),
                        ),
                      ),
                      const SizedBox(width: 16),
                      OutlinedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.image),
                        label: Text(_selectedImageName ?? 'Selecionar Foto'),
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16)),
                      ),
                      const SizedBox(width: 16),
                      FilledButton.icon(
                        onPressed: _isSaving ? null : _salvar,
                        icon: const Icon(Icons.save),
                        label: _isSaving ? const CircularProgressIndicator(color: Colors.white) : const Text('Salvar (Enter)'),
                        style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24)),
                      ),
                    ],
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Catálogo Global de Produtos',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(
                          width: 300,
                          child: TextField(
                            controller: _buscaController,
                            decoration: const InputDecoration(
                              hintText: 'Buscar por nome ou código...',
                              prefixIcon: Icon(Icons.search),
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onChanged: (val) => setState(() => _filtroBusca = val.toLowerCase()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: StreamBuilder<DatabaseEvent>(
                        stream: _produtosRef.onValue,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                            return const Center(child: Text('Nenhum produto cadastrado no catálogo global.'));
                          }

                          List<Produto> produtos = _catalogoProdutos.values.toList();

                          if (_filtroBusca.isNotEmpty) {
                            produtos = produtos.where((p) =>
                                p.codigoBarras.toLowerCase().contains(_filtroBusca) ||
                                p.nome.toLowerCase().contains(_filtroBusca)).toList();
                          }

                          produtos.sort((a, b) => a.nome.compareTo(b.nome));

                          return ListView.builder(
                            itemCount: produtos.length,
                            itemBuilder: (context, index) {
                              final p = produtos[index];
                              return ListTile(
                                leading: p.fotoUrl != null && p.fotoUrl!.isNotEmpty
                                    ? Image.network(p.fotoUrl!, width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported))
                                    : const Icon(Icons.shopping_cart, size: 40),
                                title: Text(p.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('Código de Barras: ${p.codigoBarras}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      tooltip: 'Editar',
                                      onPressed: () => _preencherParaEdicao(p),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      tooltip: 'Excluir',
                                      onPressed: () async {
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: const Text('Confirmar Exclusão'),
                                            content: Text('Deseja excluir "${p.nome}" (${p.codigoBarras})?'),
                                            actions: [
                                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                                              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir')),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          await _firebaseService.excluirProduto(p.codigoBarras);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
