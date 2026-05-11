import 'package:flutter/material.dart';

import '../../../cadastros/pages/destino/destino_list_page.dart';
import '../../../cadastros/pages/veiculo/veiculo_list_page.dart';
import '../../../cadastros/pages/motorista/motorista_list_page.dart';

class CadastrosMenuPage extends StatelessWidget {
  const CadastrosMenuPage({super.key});

  void abrirOpcao(BuildContext context, String slug) {
    if (slug == 'destino') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const DestinoListPage(),
        ),
      );
      return;
    }

    if (slug == 'veiculo') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const VeiculoListPage(),
        ),
      );
      return;
    }

    if (slug == 'motorista') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const MotoristaListPage(),
        ),
      );
      return;
    }

    if (slug == 'voltar') {
      Navigator.pop(context);
      return;
    }
  }

  IconData getIcon(String slug) {
    switch (slug) {
      case 'destino':
        return Icons.map_outlined;
      case 'veiculo':
        return Icons.directions_car_outlined;
      case 'motorista':
        return Icons.badge_outlined;
      case 'voltar':
        return Icons.arrow_back_rounded;
      default:
        return Icons.grid_view_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final opcoes = [
      {'slug': 'destino', 'titulo': 'Destino'},
      {'slug': 'veiculo', 'titulo': 'Veículo'},
      {'slug': 'motorista', 'titulo': 'Motorista'},
      // {'slug': 'voltar', 'titulo': 'Voltar ao menu principal'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F5),
      appBar: AppBar(
        title: const Text('Cadastros'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          int crossAxisCount = 1;
          double childAspectRatio = 2.8;

          if (width >= 1200) {
            crossAxisCount = 3;
            childAspectRatio = 2.2;
          } else if (width >= 700) {
            crossAxisCount = 2;
            childAspectRatio = 2.0;
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF2F7E7B),
                        Color(0xFF2B968E),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cadastros do TFD',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Acesse rapidamente os cadastros principais do transporte fora do domicílio.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Opções de cadastro',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF243533),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: GridView.builder(
                    itemCount: opcoes.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: childAspectRatio,
                    ),
                    itemBuilder: (context, index) {
                      final item = opcoes[index];

                      return _MenuCard(
                        title: item['titulo']!,
                        icon: getIcon(item['slug']!),
                        onTap: () => abrirOpcao(context, item['slug']!),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _MenuCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      elevation: 1.5,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFFD9E7E2),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5F0),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: const Color(0xFF2F7E7B),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF243533),
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Color(0xFF7A8C88),
              ),
            ],
          ),
        ),
      ),
    );
  }
}