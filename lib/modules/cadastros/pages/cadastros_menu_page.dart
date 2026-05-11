import 'package:flutter/material.dart';

import 'destino/destino_list_page.dart';
import 'veiculo/veiculo_list_page.dart';
import 'motorista/motorista_list_page.dart';

class CadastrosMenuPage extends StatelessWidget {
  const CadastrosMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cadastros'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: isMobile ? 2 : 4,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
          children: [
            _MenuCard(
              icon: Icons.map_outlined,
              title: 'DESTINO',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DestinoListPage(),
                  ),
                );
              },
            ),
            _MenuCard(
              icon: Icons.directions_car_outlined,
              title: 'VEÍCULO',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const VeiculoListPage(),
                  ),
                );
              },
            ),
            _MenuCard(
              icon: Icons.badge_outlined,
              title: 'MOTORISTA',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MotoristaListPage(),
                  ),
                );
              },
            ),
            _MenuCard(
              icon: Icons.exit_to_app,
              title: 'VOLTAR AO\nMENU PRINCIPAL',
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF62DDA0),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 54, color: const Color(0xFF256E73)),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF256E73),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}