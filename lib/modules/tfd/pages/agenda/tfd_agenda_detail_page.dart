import 'package:flutter/material.dart';

import '../../services/tfd_service.dart';
import '../../widgets/tfd_formatters.dart';
import '../../widgets/tfd_ui.dart';
import 'tfd_agenda_form_page.dart';

class TfdAgendaDetailPage extends StatefulWidget {
  final int idAgenda;

  const TfdAgendaDetailPage({
    super.key,
    required this.idAgenda,
  });

  @override
  State<TfdAgendaDetailPage> createState() => _TfdAgendaDetailPageState();
}

class _TfdAgendaDetailPageState extends State<TfdAgendaDetailPage> {
  final TfdService service = TfdService();

  bool loading = true;
  Map<String, dynamic>? detalhe;

  @override
  void initState() {
    super.initState();
    carregarDetalhe();
  }

  Future<void> carregarDetalhe() async {
    try {
      setState(() => loading = true);
      final data = await service.getAgendaDetalhe(widget.idAgenda);

      if (!mounted) return;
      setState(() => detalhe = data);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao carregar agenda')),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> _editar() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TfdAgendaFormPage(idAgenda: widget.idAgenda),
      ),
    );

    if (updated == true && mounted) {
      await carregarDetalhe();
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final paciente = Map<String, dynamic>.from(detalhe?['paciente'] ?? {});
    final veiculo = Map<String, dynamic>.from(detalhe?['veiculo'] ?? {});
    final motorista = Map<String, dynamic>.from(detalhe?['motorista'] ?? {});
    final destino = Map<String, dynamic>.from(detalhe?['destino'] ?? {});

    return Scaffold(
      body: TfdPageBackground(
        child: TfdPageContainer(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : detalhe == null
                  ? const TfdEmptyState(
                      icon: Icons.search_off_outlined,
                      title: 'Agenda não encontrada',
                      message:
                          'Não foi possível localizar os dados desta viagem no momento.',
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          TfdHeroCard(
                            title:
                                paciente['nome']?.toString() ?? 'Detalhe da agenda',
                            subtitle:
                                'Agenda #${widget.idAgenda} com visão consolidada de paciente, destino, transporte e suporte.',
                            icon: Icons.map_outlined,
                            trailing: ElevatedButton.icon(
                              onPressed: _editar,
                              icon: const Icon(Icons.edit),
                              label: const Text('Editar agenda'),
                            ),
                            chips: [
                              TfdStatusPill(
                                label: detalhe?['situacao_descricao']
                                        ?.toString() ??
                                    'Sem situação',
                                color: detalhe?['status_agenda'] == false
                                    ? Colors.grey.shade700
                                    : const Color(0xFF237A57),
                              ),
                              TfdStatusPill(
                                label: detalhe?['status_agenda'] == false
                                    ? 'Inativa'
                                    : 'Ativa',
                                color: detalhe?['status_agenda'] == false
                                    ? Colors.grey.shade700
                                    : const Color(0xFF1F9387),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          TfdResponsiveWrap(
                            children: [
                              TfdSectionCard(
                                title: 'Programação',
                                child: Column(
                                  children: [
                                    _linha('Fila vinculada', detalhe?['id_tfd_fila']),
                                    _linha(
                                      'Data de saída',
                                      TfdFormatters.date(detalhe?['data_saida']),
                                    ),
                                    _linha(
                                      'Hora de saída',
                                      TfdFormatters.time(
                                        detalhe?['hora_saida']?.toString(),
                                      ),
                                    ),
                                    _linha(
                                      'Data de retorno',
                                      TfdFormatters.date(detalhe?['data_retorno']),
                                    ),
                                    _linha(
                                      'Hora de retorno',
                                      TfdFormatters.time(
                                        detalhe?['hora_retorno']?.toString(),
                                      ),
                                    ),
                                    _linha('Tipo de vaga', detalhe?['tipo_vaga']),
                                    _linha(
                                      'Motivo da viagem',
                                      detalhe?['motivo_da_viagem'],
                                    ),
                                  ],
                                ),
                              ),
                              TfdSectionCard(
                                title: 'Paciente e contato',
                                child: Column(
                                  children: [
                                    _linha('Paciente', paciente['nome']),
                                    _linha(
                                      'CPF',
                                      TfdFormatters.document(
                                        paciente['cpf']?.toString(),
                                      ),
                                    ),
                                    _linha(
                                      'CNS',
                                      TfdFormatters.document(
                                        paciente['cns']?.toString(),
                                      ),
                                    ),
                                    _linha('Telefone', detalhe?['telefone_contato']),
                                    _linha('Local de espera', detalhe?['local_espera']),
                                    _linha(
                                      'Hora de espera',
                                      TfdFormatters.time(
                                        detalhe?['hora_espera']?.toString(),
                                      ),
                                    ),
                                    _linha(
                                      'Ponto de referência',
                                      detalhe?['ponto_referencia_espera'],
                                    ),
                                  ],
                                ),
                              ),
                              TfdSectionCard(
                                title: 'Transporte',
                                child: Column(
                                  children: [
                                    _linha('Veículo', veiculo['descricao']),
                                    _linha('Placa', veiculo['placa']),
                                    _linha('Capacidade', veiculo['capacidade']),
                                    _linha('Motorista', motorista['nome']),
                                    _linha(
                                      'Telefone motorista',
                                      motorista['telefone'],
                                    ),
                                    _linha('Destino', destino['descricao']),
                                    _linha('Cidade destino', destino['cidade']),
                                    _linha(
                                      'Telefone destino',
                                      destino['telefone'],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TfdResponsiveWrap(
                            children: [
                              TfdSectionCard(
                                title: 'Acompanhante',
                                child: Column(
                                  children: [
                                    _linha(
                                      'Possui acompanhante',
                                      detalhe?['acompanhante'] == true
                                          ? 'Sim'
                                          : 'Não',
                                    ),
                                    _linha('Nome', detalhe?['acompanhante_nome']),
                                    _linha(
                                      'CPF',
                                      TfdFormatters.document(
                                        detalhe?['acompanhante_cpf']?.toString(),
                                      ),
                                    ),
                                    _linha(
                                      'Telefone',
                                      detalhe?['acompanhante_telefone'],
                                    ),
                                  ],
                                ),
                              ),
                              TfdSectionCard(
                                title: 'Observações e rastreio',
                                child: Column(
                                  children: [
                                    _linha(
                                      'Observação para viagem',
                                      detalhe?['observacao_para_viagem'],
                                    ),
                                    _linha(
                                      'Anotações da viagem',
                                      detalhe?['anotacoes_da_viagem'],
                                    ),
                                    _linha(
                                      'Procedimentos SIGTAP',
                                      detalhe?['procedimentos_sigtap'],
                                    ),
                                    _linha(
                                      'Código SIGTAP',
                                      detalhe?['codigo_sigtap_tfd'],
                                    ),
                                    _linha(
                                      'Criado em',
                                      TfdFormatters.dateTime(detalhe?['created_at']),
                                    ),
                                    _linha(
                                      'Atualizado em',
                                      TfdFormatters.dateTime(detalhe?['updated_at']),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _linha(String titulo, dynamic valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              titulo,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(TfdFormatters.text(valor))),
        ],
      ),
    );
  }
}
