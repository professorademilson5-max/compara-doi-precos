import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
import '../providers/app_provider.dart';

class SemCadastroScreen extends StatefulWidget {
  const SemCadastroScreen({super.key});

  @override
  State<SemCadastroScreen> createState() => _SemCadastroScreenState();
}

class _SemCadastroScreenState extends State<SemCadastroScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  Map<String, String> _pendencias = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarPendencias();
  }

  Future<void> _carregarPendencias() async {
    setState(() => _isLoading = true);
    final pendencias = await _firebaseService.listarSemCadastro();
    setState(() {
      _pendencias = pendencias;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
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
                    'Produtos Pendentes ("Sem Cadastro" reportados pelo App)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Atualizar',
                    onPressed: _carregarPendencias,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _pendencias.isEmpty
                        ? const Center(child: Text('Nenhum produto pendente no momento.'))
                        : ListView.builder(
                            itemCount: _pendencias.length,
                            itemBuilder: (context, index) {
                              final entry = _pendencias.entries.elementAt(index);
                              final cb = entry.key;
                              final info = entry.value;

                              return ListTile(
                                leading: const Icon(Icons.warning_amber, color: Colors.orange, size: 36),
                                title: Text('Código de Barras: $cb', style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('Reportado por: $info'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    FilledButton.icon(
                                      icon: const Icon(Icons.add, size: 18),
                                      label: const Text('Cadastrar Agora'),
                                      onPressed: () {
                                        Provider.of<AppProvider>(context, listen: false)
                                            .navigateToProdutosWithBarcode(cb);
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.grey),
                                      tooltip: 'Descartar',
                                      onPressed: () async {
                                        await _firebaseService.removerSemCadastro(cb);
                                        _carregarPendencias();
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
