import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/tfd_menu_item_model.dart';
import '../services/tfd_service.dart';
import 'fila/tfd_fila_page.dart';

/*
  Tela equivalente ao menu principal do TFD do Yii.

  Aqui mostramos os botões:
  - Fila
  - Agenda
  - Cadastros
*/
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
    service = TfdService(Dio());
    carregarMenu();
  }

  Future<void> carregarMenu() async {
    try {
      setState(() => loading = true);

      final menu = await service.getMenu();

      setState(() {
        items = menu.where((item) => item.enabled).toList();
      });
    } catch (e) {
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
        return Icons.groups;
      case 'calendar_month':
        return Icons.calendar_month;
      case 'note_add':
        return Icons.note_add;
      default:
        return Icons.grid_view;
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

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Abrir módulo: ${item.titulo}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Módulo TFD'),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  const Text(
                    'Módulo TFD - Menu principal',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  Expanded(
                    child: GridView.builder(
                      itemCount: items.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.1,
                      ),
                      itemBuilder: (context, index) {
                        final item = items[index];

                        return InkWell(
                          onTap: () => abrirModulo(item),
                          borderRadius: BorderRadius.circular(16),
                          child: Card(
                            color: const Color(0xFF63ECA8),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    getIcon(item.icon),
                                    size: 60,
                                    color: Colors.teal[800],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    item.titulo,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.teal[900],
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
                ],
              ),
            ),
    );
  }
}