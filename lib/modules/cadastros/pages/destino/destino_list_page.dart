import 'package:flutter/material.dart';
import '../../models/destino_model.dart';
import '../../services/cadastros_service.dart';
import 'destino_form_page.dart';

class DestinoListPage extends StatefulWidget {
  const DestinoListPage({super.key});

  @override
  State<DestinoListPage> createState() => _DestinoListPageState();
}

class _DestinoListPageState extends State<DestinoListPage> {
  final service = CadastrosService();
  bool loading = true;
  List<DestinoModel> lista = [];

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    setState(() => loading = true);
    try {
      lista = await service.getDestinos();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Destinos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ok = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const DestinoFormPage(),
            ),
          );
          if (ok == true) carregar();
        },
        child: const Icon(Icons.add),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: carregar,
              child: lista.isEmpty
                  ? const Center(child: Text('Nenhum destino encontrado'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: lista.length,
                      itemBuilder: (_, index) {
                        final item = lista[index];
                        return Card(
                          child: ListTile(
                            title: Text(item.descricao),
                            subtitle: Text(
                              isMobile
                                  ? '${item.endereco}\n${item.telefones}'
                                  : 'CNES: ${item.cnes} | Bairro: ${item.bairro} | Telefone: ${item.telefones}\n${item.endereco}',
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () async {
                                final ok = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DestinoFormPage(model: item),
                                  ),
                                );
                                if (ok == true) carregar();
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}