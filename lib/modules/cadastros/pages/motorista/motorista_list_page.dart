import 'package:flutter/material.dart';
import '../../models/motorista_model.dart';
import '../../services/cadastros_service.dart';
import 'motorista_form_page.dart';

class MotoristaListPage extends StatefulWidget {
  const MotoristaListPage({super.key});

  @override
  State<MotoristaListPage> createState() => _MotoristaListPageState();
}

class _MotoristaListPageState extends State<MotoristaListPage> {
  final service = CadastrosService();
  bool loading = true;
  List<MotoristaModel> lista = [];

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    setState(() => loading = true);
    try {
      lista = await service.getMotoristas();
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
        title: const Text('Motoristas'),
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
              builder: (_) => const MotoristaFormPage(),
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
                    title: Text('CNH: ${item.cnhRegistro}'),
                    subtitle: Text(
                      'Categoria: ${item.cnhCategoria} | Sexo: ${item.idCadSexo} | Cidadão: ${item.idCadCidadao ?? "-"}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () async {
                        final ok = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MotoristaFormPage(model: item),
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