import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/auth_service.dart';
import 'produtos_screen.dart';
import 'apoiadores_screen.dart';
import 'sem_cadastro_screen.dart';
import 'empresas_screen.dart';

class MainLayout extends StatelessWidget {
  final AuthService authService;

  const MainLayout({super.key, required this.authService});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    final List<Widget> screens = [
      const ProdutosScreen(),
      const ApoiadoresScreen(),
      const SemCadastroScreen(),
      const EmpresasScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compara Dois Preços - Painel Administrativo'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                authService.currentUser?.email ?? '',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () => authService.signOut(),
          ),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: appProvider.selectedIndex,
            onDestinationSelected: (int index) {
              appProvider.setIndex(index);
            },
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.inventory_2),
                label: Text('Produtos'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.store),
                label: Text('Ofertas / Apoiadores'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.warning_amber),
                label: Text('Sem Cadastro'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.business),
                label: Text('Empresas'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: screens[appProvider.selectedIndex],
          ),
        ],
      ),
    );
  }
}
