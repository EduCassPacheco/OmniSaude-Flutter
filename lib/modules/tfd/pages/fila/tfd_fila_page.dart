import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/tfd_fila_item_model.dart';
import '../../services/tfd_service.dart';
import 'tfd_fila_detail_page.dart';
import 'tfd_fila_create_page.dart';
import 'tfd_fila_doc_page.dart';

class TfdFilaPage extends StatefulWidget {
  const TfdFilaPage({Key? key}) : super(key: key);

  @override
  State<TfdFilaPage> createState() => _TfdFilaPageState();
}

class _TfdFilaPageState extends State<TfdFilaPage> {
  late final TfdService service;

  bool loading = true;
  List<TfdFilaItemModel> itens = [];

  final TextEditingController buscaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    service = TfdService();
    carregarFila();
  }

  @override
  void dispose() {
    buscaController.dispose();
    super.dispose();
  }

  Future<void> carregarFila({String busca = ''}) async {
    try {
      setState(() => loading = true);

      final lista = await service.getFila(busca: busca);

      setState(() {
        itens = lista;
      });
    } catch (e) {
      print('Erro ao carregar fila: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao carregar fila do TFD')),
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

  String formatDocumento(String? valor) {
    if (valor == null || valor.trim().isEmpty) return '-';

    final texto = valor.trim();

    if (texto.toLowerCase().startsWith('fake')) {
      return '-';
    }

    return texto;
  }

  String formatDataBr(String? valor) {
    if (valor == null || valor.trim().isEmpty) return '-';

    try {
      final data = DateTime.parse(valor);
      return DateFormat('dd/MM/yyyy').format(data);
    } catch (_) {
      try {
        final texto = valor.trim().replaceAll(' ', 'T');
        final data = DateTime.parse(texto);
        return DateFormat('dd/MM/yyyy').format(data);
      } catch (_) {
        return '-';
      }
    }
  }

  void abrirDetalhe(TfdFilaItemModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TfdFilaDetailPage(id: item.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fila TFD'), centerTitle: true),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TfdFilaDocPage()),
          );

          if (created == true && mounted) {
            await carregarFila(busca: buscaController.text.trim());
            setState(() {});
          }
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: buscaController,
                  decoration: const InputDecoration(
                    hintText: 'Buscar por nome ou CPF',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (value) {
                    carregarFila(busca: value.trim());
                  },
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      carregarFila(busca: buscaController.text.trim());
                    },
                    child: const Text('Buscar'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : itens.isEmpty
                    ? const Center(
                        child: Text('Nenhum paciente encontrado na fila'),
                      )
                    : RefreshIndicator(
                        onRefresh: () =>
                            carregarFila(busca: buscaController.text.trim()),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                          itemCount: itens.length,
                          itemBuilder: (context, index) {
                            final item = itens[index];

                            return InkWell(
                              onTap: () => abrirDetalhe(item),
                              borderRadius: BorderRadius.circular(12),
                              child: Card(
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
                                      Text('CPF: ${formatDocumento(item.cpf)}'),
                                      Text('CNS: ${formatDocumento(item.cns)}'),
                                      Text(
                                        'Telefone: ${item.telefoneContato ?? '-'}',
                                      ),
                                      Text(
                                        'Data entrada: ${formatDataBr(item.dataEntrada)}',
                                      ),
                                      Text(
                                        'Data saída: ${formatDataBr(item.dataSaida)}',
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 10,
                                        runSpacing: 8,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: getStatusCor(item.status),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              getStatusTexto(item.status),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            'Autorização: ${item.autorizacao ?? '-'}',
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.edit),
                                            onPressed: () async {
                                              final updated =
                                                  await Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      TfdFilaCreatePage(
                                                    idFila: item.id,
                                                  ),
                                                ),
                                              );

                                              if (updated == true && mounted) {
                                                await carregarFila(
                                                  busca: buscaController.text
                                                      .trim(),
                                                );
                                                setState(() {});
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
