import 'package:flutter/material.dart';
import '../models/tfd_menu_item_model.dart';
import '../services/tfd_service.dart';
import 'agenda/tfd_agenda_page.dart';
import 'fila/tfd_fila_page.dart';
import 'cadastros/cadastros_menu_page.dart';

class TfdMenuPage extends StatefulWidget {
  const TfdMenuPage({Key? key}) : super(key: key);

  @override
  State<TfdMenuPage> createState() => _TfdMenuPageState();
}

class _TfdMenuPageState extends State<TfdMenuPage> {
  late final TfdService service;

  bool loading = true;
  List<TfdMenuItemModel> items = [];

  @override
  void initState() {
    super.initState();
    service = TfdService();
    carregarMenu();
  }

  Future<void> carregarMenu() async {
    try {
      setState(() => loading = true);

      final menu = await service.getMenu();

      if (!mounted) return;
      setState(() {
        items = menu.where((item) => item.enabled).toList();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao carregar menu do TFD'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  IconData getIcon(String iconName) {
    switch (iconName) {
      case 'groups':
        return Icons.groups_rounded;
      case 'calendar_month':
        return Icons.calendar_month_rounded;
      case 'note_add':
        return Icons.note_add_rounded;
      default:
        return Icons.grid_view_rounded;
    }
  }

  void abrirModulo(TfdMenuItemModel item) {
    if (item.slug == 'fila') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const TfdFilaPage(),
        ),
      );
      return;
    }

    if (item.slug == 'agenda') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const TfdAgendaPage(),
        ),
      );
      return;
    }

       if (item.slug == 'cadastros') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CadastrosMenuPage(),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Abrir módulo: ${item.titulo}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F5),
      appBar: AppBar(
        title: const Text('Módulo TFD'),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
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
                              'Módulo TFD',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Acesse rapidamente os módulos principais do transporte fora do domicílio.',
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
                        'Menu principal',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF243533),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: GridView.builder(
                          itemCount: items.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: childAspectRatio,
                          ),
                          itemBuilder: (context, index) {
                            final item = items[index];

                            return _MenuCard(
                              title: item.titulo,
                              icon: getIcon(item.icon),
                              onTap: () => abrirModulo(item),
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