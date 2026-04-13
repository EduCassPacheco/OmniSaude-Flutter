import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../services/tfd_service.dart';

class TfdFilaDetailPage extends StatefulWidget {
  final int id;

  const TfdFilaDetailPage({
    Key? key,
    required this.id,
  }) : super(key: key);

  @override
  State<TfdFilaDetailPage> createState() => _TfdFilaDetailPageState();
}

class _TfdFilaDetailPageState extends State<TfdFilaDetailPage> {
  late final TfdService service;

  bool loading = true;
  Map<String, dynamic>? detalhe;

  @override
  void initState() {
    super.initState();
    service = TfdService(Dio());
    carregarDetalhe();
  }

  Future<void> carregarDetalhe() async {
    try {
      setState(() => loading = true);

      final data = await service.getFilaDetalhe(widget.id);
      

      setState(() {
        detalhe = data;
      });
    } catch (e) {
      print('Erro ao carregar detalhe: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao carregar detalhe da fila'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }
  

  Widget linha(String titulo, dynamic valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$titulo:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(valor?.toString().isNotEmpty == true
                ? valor.toString()
                : '-'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detalhe da Fila #${widget.id}'),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : detalhe == null
              ? const Center(child: Text('Detalhe não encontrado'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Dados da Fila',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          linha('ID Fila', detalhe!['id']),
                          linha('Data entrada', detalhe!['data_entrada']),
                          linha('Data saída', detalhe!['data_saida']),
                          linha('Status', detalhe!['status']),
                          linha('Autorização', detalhe!['autorizacao']),
                          linha('Created at', detalhe!['created_at']),
                          linha('Updated at', detalhe!['updated_at']),

                          const Divider(height: 30),

                          const Text(
                            'Dados do Cidadão',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          linha('Nome', detalhe!['nome']),
                          linha('Nome social', detalhe!['nome_social']),
                          linha('Nome mãe', detalhe!['nome_mae']),
                          linha('Nome pai', detalhe!['nome_pai']),
                          linha('CPF', detalhe!['cpf']),
                          linha('CNS', detalhe!['cns']),
                          linha('RG', detalhe!['rg']),
                          linha('Telefone', detalhe!['telefone_contato']),
                          linha('Nascimento', detalhe!['data_nascimento']),
                          linha('Logradouro', detalhe!['logradouro']),
                          linha('CEP', detalhe!['cep']),
                          linha('Bairro', detalhe!['bairro']),
                          linha('Observação', detalhe!['observacao']),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}