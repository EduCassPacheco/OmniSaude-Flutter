import 'package:flutter/material.dart';
import '../../models/veiculo_model.dart';
import '../../services/cadastros_service.dart';
import 'veiculo_form_page.dart';

class VeiculoListPage extends StatefulWidget {
  const VeiculoListPage({super.key});

  @override
  State<VeiculoListPage> createState() => _VeiculoListPageState();
}

class _VeiculoListPageState extends State<VeiculoListPage> {
  final service = CadastrosService();
  bool loading = true;
  List<VeiculoModel> lista = [];

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    setState(() => loading = true);
    try {
      lista = await service.getVeiculos();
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Veículos'),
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
              builder: (_) => const VeiculoFormPage(),
            ),
          );
          if (ok == true) carregar();
        },
        child: const Icon(Icons.add),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: lista.length,
              itemBuilder: (_, index) {
                final item = lista[index];
                return Card(
                  child: ListTile(
                    title: Text('${item.marca} - ${item.modelo}'),
                    subtitle: Text(
                      'Placa: ${item.placa ?? "-"} | Ano: ${item.ano} | Vagas: ${item.quantidadeVaga}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () async {
                        final ok = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VeiculoFormPage(model: item),
                          ),
                        );
                        if (ok == true) carregar();
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}