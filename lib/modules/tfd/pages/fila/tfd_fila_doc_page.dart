import 'package:flutter/material.dart';
import 'tfd_fila_create_page.dart';

class TfdFilaDocPage extends StatefulWidget {
  const TfdFilaDocPage({Key? key}) : super(key: key);

  @override
  State<TfdFilaDocPage> createState() => _TfdFilaDocPageState();
}

class _TfdFilaDocPageState extends State<TfdFilaDocPage> {
  final TextEditingController docController = TextEditingController();

  @override
  void dispose() {
    docController.dispose();
    super.dispose();
  }

  Future<void> continuar() async {
    final doc = docController.text.trim().replaceAll(RegExp(r'\D'), '');

    if (doc.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Digite CPF ou CNS')));
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TfdFilaCreatePage(doc: doc)),
    );

    if (result == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar por documento'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Digite CPF ou CNS do paciente',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: docController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'CPF ou CNS',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => continuar(),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: continuar,
                        child: const Text('Continuar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
