import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../models/tfd_fila_item_model.dart';
import '../../services/tfd_service.dart';

class TfdFilaPage extends StatefulWidget {
  const TfdFilaPage({Key? key}) : super(key: key);

  @override
  State<TfdFilaPage> createState() => _TfdFilaPageState();
}

class _TfdFilaPageState extends State<TfdFilaPage> {
  late final TfdService service;

  bool loading = true;
  List<TfdFilaItemModel> itens = [];

  @override
  void initState() {
    super.initState();
    service = TfdService(Dio());
    carregarFila();
  }

  Future<void> carregarFila() async {
    try {
      setState(() => loading = true);

      final lista = await service.getFila();

      setState(() {
        itens = lista;
      });
    } catch (e) {
      print('Erro ao carregar fila: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao carregar fila do TFD'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  String getStatusTexto(int? status) {
    switch (status) {
      case 1:
        return 'Na fila';
      case 2:
        return 'Em andamento';
      case 3:
        return 'Finalizado';
      default:
        return 'Não informado';
    }
  }

  Color getStatusCor(int? status) {
    switch (status) {
      case 1:
        return Colors.orange;
      case 2:
        return Colors.blue;
      case 3:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fila TFD'),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : itens.isEmpty
              ? const Center(
                  child: Text('Nenhum paciente encontrado na fila'),
                )
              : RefreshIndicator(
                  onRefresh: carregarFila,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: itens.length,
                    itemBuilder: (context, index) {
                      final item = itens[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.nome ?? 'Sem nome',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),

                              Text('CPF: ${item.cpf ?? '-'}'),
                              Text('CNS: ${item.cns ?? '-'}'),
                              Text('Telefone: ${item.telefoneContato ?? '-'}'),
                              Text('Data entrada: ${item.dataEntrada ?? '-'}'),
                              Text('Data saída: ${item.dataSaida ?? '-'}'),

                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: getStatusCor(item.status),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      getStatusTexto(item.status),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Autorização: ${item.autorizacao ?? '-'}',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}