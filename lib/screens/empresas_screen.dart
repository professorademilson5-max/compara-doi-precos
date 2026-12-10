import 'package:flutter/material.dart';
import '../models/empresa.dart';
import '../services/firebase_service.dart';

class EmpresasScreen extends StatefulWidget {
  const EmpresasScreen({super.key});

  @override
  State<EmpresasScreen> createState() => _EmpresasScreenState();
}

class _EmpresasScreenState extends State<EmpresasScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  List<Empresa> _empresas = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _carregarEmpresas();
  }

  Future<void> _carregarEmpresas() async {
    setState(() => _isLoading = true);
    final empresas = await _firebaseService.listarEmpresas();
    setState(() {
      _empresas = empresas;
      _isLoading = false;
    });
  }

  void _abrirFormularioEmpresa({Empresa? empresaParaEditar}) {
    final nomeEmpresaController = TextEditingController(text: empresaParaEditar?.nomeEmpresa ?? '');
    final nomeController = TextEditingController(text: empresaParaEditar?.nome ?? '');
    final cnpjController = TextEditingController(text: empresaParaEditar?.cnpj ?? '');
    final cepController = TextEditingController(text: empresaParaEditar?.cep ?? '');
    final cidadeController = TextEditingController(text: empresaParaEditar?.cidade ?? '');
    final enderecoController = TextEditingController(text: empresaParaEditar?.endereco ?? '');
    final emailController = TextEditingController(text: empresaParaEditar?.email ?? '');
    final sacController = TextEditingController(text: empresaParaEditar?.sac ?? '');
    final siteController = TextEditingController(text: empresaParaEditar?.site ?? '');
    final industriaController = TextEditingController(text: empresaParaEditar?.industria ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(empresaParaEditar == null ? 'Cadastrar Empresa / Fabricante' : 'Editar Empresa'),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomeEmpresaController,
                  enabled: empresaParaEditar == null,
                  decoration: const InputDecoration(labelText: 'Identificador / Chave (Ex: Nestle)'),
                ),
                const SizedBox(height: 12),
                TextField(controller: nomeController, decoration: const InputDecoration(labelText: 'Nome Comercial')),
                const SizedBox(height: 12),
                TextField(controller: cnpjController, decoration: const InputDecoration(labelText: 'CNPJ')),
                const SizedBox(height: 12),
                TextField(controller: cepController, decoration: const InputDecoration(labelText: 'CEP')),
                const SizedBox(height: 12),
                TextField(controller: cidadeController, decoration: const InputDecoration(labelText: 'Cidade')),
                const SizedBox(height: 12),
                TextField(controller: enderecoController, decoration: const InputDecoration(labelText: 'Endereço')),
                const SizedBox(height: 12),
                TextField(controller: emailController, decoration: const InputDecoration(labelText: 'E-mail SAC')),
                const SizedBox(height: 12),
                TextField(controller: sacController, decoration: const InputDecoration(labelText: 'Telefone SAC')),
                const SizedBox(height: 12),
                TextField(controller: siteController, decoration: const InputDecoration(labelText: 'Site')),
                const SizedBox(height: 12),
                TextField(controller: industriaController, decoration: const InputDecoration(labelText: 'Indústria / Segmento')),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              final chave = nomeEmpresaController.text.trim();
              if (chave.isEmpty) return;

              Navigator.pop(ctx);
              setState(() => _isLoading = true);

              final empresa = Empresa(
                nomeEmpresa: chave,
                nome: nomeController.text.trim(),
                cep: cepController.text.trim(),
                cidade: cidadeController.text.trim(),
                cnpj: cnpjController.text.trim(),
                email: emailController.text.trim(),
                endereco: enderecoController.text.trim(),
                industria: industriaController.text.trim(),
                outros: '',
                produzido: '',
                quimico: '',
                sac: sacController.text.trim(),
                site: siteController.text.trim(),
              );

              await _firebaseService.salvarEmpresa(empresa);
              await _carregarEmpresas();
            },
            child: const Text('Salvar'),
          ),
        ],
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Cadastro de Empresas e Fabricantes',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  FilledButton.icon(
                    onPressed: () => _abrirFormularioEmpresa(),
                    icon: const Icon(Icons.add),
                    label: const Text('Nova Empresa'),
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
                    : _empresas.isEmpty
                        ? const Center(child: Text('Nenhuma empresa cadastrada.'))
                        : ListView.builder(
                            itemCount: _empresas.length,
                            itemBuilder: (context, index) {
                              final e = _empresas[index];
                              return ListTile(
                                leading: const Icon(Icons.business, size: 40),
                                title: Text(e.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('CNPJ: ${e.cnpj} | SAC: ${e.sac} | Site: ${e.site}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () => _abrirFormularioEmpresa(empresaParaEditar: e),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () async {
                                        await _firebaseService.excluirEmpresa(e.nomeEmpresa);
                                        _carregarEmpresas();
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
