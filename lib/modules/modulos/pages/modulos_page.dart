import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tfd_futter/modules/estoque/pages/estoque_acess_page.dart';
import 'package:tfd_futter/modules/estoque/pages/estoque_menu_page.dart';

import '../../../models/modulo_model.dart';
import '../../municipio/pages/selecionar_municipio_page.dart';
import '../../tfd/pages/tfd_acess_page.dart';
import '../../cadastros/pages/cadastros_menu_page.dart';

class ModulosPage extends StatefulWidget {
  final List<ModuloModel> modulos;

  const ModulosPage({Key? key, required this.modulos}) : super(key: key);

  @override
  State<ModulosPage> createState() => _ModulosPageState();
}

class _ModulosPageState extends State<ModulosPage> {
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('base');
    await prefs.remove('username');
    await prefs.remove('email');

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SelecionarMunicipioPage()),
      (_) => false,
    );
  }

  IconData _getIcon(String slug) {
    switch (slug.toLowerCase()) {
      case 'tfd':
        return Icons.local_taxi_rounded;
      case 'fila':
        return Icons.groups_rounded;
      case 'agenda':
        return Icons.calendar_month_rounded;
      case 'cadastros':
        return Icons.badge_rounded;
      case 'estoque':
        return Icons.inventory_2_rounded;
      default:
        return Icons.grid_view_rounded;
    }
  }

  void _abrirModulo(ModuloModel modulo) {
    if (modulo.slug == 'tfd') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const TfdAccessPage()),
      );
      return;
    }
    if (modulo.slug == 'cadastros') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CadastrosMenuPage()),
      );
      return;
    }
    if (modulo.slug == 'estoque') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const EstoqueAccessPage()),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Módulo ${modulo.nome} ainda não implementado')),
    );
  }

  int _getCrossAxisCount(double width) {
    if (width >= 1200) return 4;
    if (width >= 800) return 3;
    if (width >= 560) return 2;
    return 1;
  }

  double _getChildAspectRatio(double width) {
    if (width >= 1200) return 1.45;
    if (width >= 800) return 1.35;
    if (width >= 560) return 1.25;
    return 1.9;
  }

  @override
  Widget build(BuildContext context) {
    final modulos = widget.modulos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Módulos'),
        centerTitle: true,
        actions: [
          IconButton(onPressed: logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Container(
        width: double.infinity,
        color: const Color(0xFFF4F8F6),
        child: modulos.isEmpty
            ? const Center(child: Text('Nenhum módulo disponível'))
            : LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = _getCrossAxisCount(
                    constraints.maxWidth,
                  );
                  final childAspectRatio = _getChildAspectRatio(
                    constraints.maxWidth,
                  );

                  return Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1280),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// 🔥 HERO (igual ao TFD)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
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
                                    'Módulos do sistema',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Escolha um módulo para acessar as funcionalidades disponíveis.',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),

                            const SizedBox(height: 20),

                            Expanded(
                              child: GridView.builder(
                                itemCount: modulos.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: crossAxisCount,
                                      crossAxisSpacing: 16,
                                      mainAxisSpacing: 16,
                                      childAspectRatio: childAspectRatio,
                                    ),
                                itemBuilder: (context, index) {
                                  final modulo = modulos[index];

                                  return _ModuloCard(
                                    title: modulo.nome,
                                    icon: _getIcon(modulo.slug),
                                    onTap: () => _abrirModulo(modulo),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _ModuloCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _ModuloCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_ModuloCard> createState() => _ModuloCardState();
}

class _ModuloCardState extends State<_ModuloCard> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = hovered
        ? const Color(0xFF2F7E7B)
        : const Color(0xFFD8E6E0);

    return MouseRegion(
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.identity()..translate(0.0, hovered ? -3.0 : 0.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(hovered ? 0.10 : 0.05),
              blurRadius: hovered ? 18 : 10,
              offset: Offset(0, hovered ? 8 : 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2F7E7B).withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.icon,
                      size: 30,
                      color: const Color(0xFF2F7E7B),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF213534),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Abrir módulo',
                    style: TextStyle(fontSize: 13, color: Color(0xFF6C7C7A)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
