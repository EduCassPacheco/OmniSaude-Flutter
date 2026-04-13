import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../models/tfd_agenda_form_data_model.dart';
import '../../models/tfd_simple_option_model.dart';
import '../../services/tfd_service.dart';
import '../../widgets/tfd_ui.dart';

class TfdAgendaFormPage extends StatefulWidget {
  final int? idAgenda;

  const TfdAgendaFormPage({
    super.key,
    this.idAgenda,
  });

  bool get isEdit => idAgenda != null;

  @override
  State<TfdAgendaFormPage> createState() => _TfdAgendaFormPageState();
}

class _TfdAgendaFormPageState extends State<TfdAgendaFormPage> {
  final TfdService service = TfdService();

  bool loading = true;
  bool saving = false;

  TfdAgendaFormDataModel? formData;

  int? idTfdFila;
  int? idCadVeiculo;
  int? idCadMotorista;
  int? idCadDestino;
  int? situacao = 1;
  String? tipoVaga;
  String? motivoDaViagem;
  bool statusAgenda = true;
  bool acompanhante = false;

  final dataSaidaController = TextEditingController();
  final horaSaidaController = TextEditingController();
  final dataRetornoController = TextEditingController();
  final horaRetornoController = TextEditingController();
  final cidadeOrigemController = TextEditingController();
  final cidadeDestinoController = TextEditingController();
  final localEsperaController = TextEditingController();
  final horaEsperaController = TextEditingController();
  final telefoneContatoController = TextEditingController();
  final pontoReferenciaController = TextEditingController();
  final observacaoViagemController = TextEditingController();
  final anotacoesViagemController = TextEditingController();
  final procedimentosController = TextEditingController();
  final codigoSigtapController = TextEditingController();
  final acompanhanteNomeController = TextEditingController();
  final acompanhanteCpfController = TextEditingController();
  final acompanhanteTelefoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    carregarTela();
  }

  @override
  void dispose() {
    dataSaidaController.dispose();
    horaSaidaController.dispose();
    dataRetornoController.dispose();
    horaRetornoController.dispose();
    cidadeOrigemController.dispose();
    cidadeDestinoController.dispose();
    localEsperaController.dispose();
    horaEsperaController.dispose();
    telefoneContatoController.dispose();
    pontoReferenciaController.dispose();
    observacaoViagemController.dispose();
    anotacoesViagemController.dispose();
    procedimentosController.dispose();
    codigoSigtapController.dispose();
    acompanhanteNomeController.dispose();
    acompanhanteCpfController.dispose();
    acompanhanteTelefoneController.dispose();
    super.dispose();
  }

  Future<void> carregarTela() async {
    try {
      setState(() => loading = true);

      final data = await service.getAgendaFormData();
      formData = data;
      tipoVaga = data.tipoVagaOptions.isNotEmpty
          ? data.tipoVagaOptions.first.value.toString()
          : null;
      motivoDaViagem = data.motivoViagemOptions.isNotEmpty
          ? data.motivoViagemOptions.first.value.toString()
          : null;
      situacao = _toInt(
        data.situacaoOptions.isNotEmpty ? data.situacaoOptions.first.value : 1,
      );

      if (widget.isEdit) {
        final detalhe = await service.getAgendaDetalhe(widget.idAgenda!);
        _preencherEdicao(detalhe);
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao carregar formulário da agenda')),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void _preencherEdicao(Map<String, dynamic> detalhe) {
    idTfdFila = _toInt(detalhe['id_tfd_fila']);
    idCadVeiculo = _toInt(detalhe['id_cad_veiculo']);
    idCadMotorista = _toInt(detalhe['id_cad_motorista']);
    idCadDestino = _toInt(detalhe['id_cad_destino']);
    tipoVaga = detalhe['tipo_vaga']?.toString();
    motivoDaViagem = detalhe['motivo_da_viagem']?.toString();
    situacao = _toInt(detalhe['situacao']) ?? situacao;
    statusAgenda = detalhe['status_agenda'] != false;
    acompanhante = detalhe['acompanhante'] == true;

    dataSaidaController.text = _formatDateForInput(detalhe['data_saida']);
    horaSaidaController.text = _formatTimeForInput(detalhe['hora_saida']);
    dataRetornoController.text = _formatDateForInput(detalhe['data_retorno']);
    horaRetornoController.text = _formatTimeForInput(detalhe['hora_retorno']);
    cidadeOrigemController.text = detalhe['cidade_origem']?.toString() ?? '';
    cidadeDestinoController.text = detalhe['cidade_destino']?.toString() ?? '';
    localEsperaController.text = detalhe['local_espera']?.toString() ?? '';
    horaEsperaController.text = _formatTimeForInput(detalhe['hora_espera']);
    telefoneContatoController.text =
        detalhe['telefone_contato']?.toString() ?? '';
    pontoReferenciaController.text =
        detalhe['ponto_referencia_espera']?.toString() ?? '';
    observacaoViagemController.text =
        detalhe['observacao_para_viagem']?.toString() ?? '';
    anotacoesViagemController.text =
        detalhe['anotacoes_da_viagem']?.toString() ?? '';
    procedimentosController.text =
        detalhe['procedimentos_sigtap']?.toString() ?? '';
    codigoSigtapController.text =
        detalhe['codigo_sigtap_tfd']?.toString() ?? '';
    acompanhanteNomeController.text =
        detalhe['acompanhante_nome']?.toString() ?? '';
    acompanhanteCpfController.text =
        detalhe['acompanhante_cpf']?.toString() ?? '';
    acompanhanteTelefoneController.text =
        detalhe['acompanhante_telefone']?.toString() ?? '';
  }

  int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  String _formatDateForInput(dynamic value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) return '';

    final parts = text.split('-');
    if (parts.length == 3) {
      return '${parts[2].substring(0, 2)}/${parts[1]}/${parts[0]}';
    }

    return text;
  }

  String _formatTimeForInput(dynamic value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) return '';
    return text.length >= 5 ? text.substring(0, 5) : text;
  }

  String? _toApiDate(String text) {
    final value = text.trim();
    if (value.isEmpty) return null;

    final parts = value.split('/');
    if (parts.length != 3) return value;

    return '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
  }

  String? _sanitizeText(String text) {
    final value = text.trim();
    return value.isEmpty ? null : value;
  }

  List<DropdownMenuItem<int>> _dropdownItems(List<TfdSimpleOptionModel> options) {
    return options
        .map((item) {
          final value = _toInt(item.value);
          if (value == null) return null;

          return DropdownMenuItem<int>(
            value: value,
            child: Text(item.label, overflow: TextOverflow.ellipsis),
          );
        })
        .whereType<DropdownMenuItem<int>>()
        .toList();
  }

  List<DropdownMenuItem<String>> _stringItems(
    List<TfdSimpleOptionModel> options,
  ) {
    return options
        .map(
          (item) => DropdownMenuItem<String>(
            value: item.value.toString(),
            child: Text(item.label, overflow: TextOverflow.ellipsis),
          ),
        )
        .toList();
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    controller.text =
        '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
  }

  Future<void> _pickTime(TextEditingController controller) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked == null) return;

    controller.text =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
  }

  Future<void> salvar() async {
    if (idCadVeiculo == null ||
        idCadDestino == null ||
        dataSaidaController.text.trim().isEmpty ||
        horaSaidaController.text.trim().isEmpty ||
        localEsperaController.text.trim().isEmpty ||
        horaEsperaController.text.trim().isEmpty ||
        telefoneContatoController.text.trim().isEmpty ||
        (tipoVaga == null || tipoVaga!.isEmpty) ||
        (motivoDaViagem == null || motivoDaViagem!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha os campos obrigatórios da agenda'),
        ),
      );
      return;
    }

    try {
      setState(() => saving = true);

      final payload = {
        'id_tfd_fila': idTfdFila,
        'id_cad_veiculo': idCadVeiculo,
        'id_cad_motorista': idCadMotorista,
        'id_cad_destino': idCadDestino,
        'tipo_vaga': tipoVaga,
        'data_saida': _toApiDate(dataSaidaController.text),
        'hora_saida': _sanitizeText(horaSaidaController.text),
        'data_retorno': _toApiDate(dataRetornoController.text),
        'hora_retorno': _sanitizeText(horaRetornoController.text),
        'cidade_origem': _sanitizeText(cidadeOrigemController.text),
        'cidade_destino': _sanitizeText(cidadeDestinoController.text),
        'local_espera': _sanitizeText(localEsperaController.text),
        'hora_espera': _sanitizeText(horaEsperaController.text),
        'telefone_contato': _sanitizeText(telefoneContatoController.text),
        'ponto_referencia_espera': _sanitizeText(pontoReferenciaController.text),
        'observacao_para_viagem':
            _sanitizeText(observacaoViagemController.text),
        'anotacoes_da_viagem': _sanitizeText(anotacoesViagemController.text),
        'procedimentos_sigtap': _sanitizeText(procedimentosController.text),
        'codigo_sigtap_tfd': _sanitizeText(codigoSigtapController.text),
        'motivo_da_viagem': motivoDaViagem,
        'status_agenda': statusAgenda,
        'situacao': situacao,
        'acompanhante': acompanhante,
        'acompanhante_nome':
            acompanhante ? _sanitizeText(acompanhanteNomeController.text) : null,
        'acompanhante_cpf':
            acompanhante ? _sanitizeText(acompanhanteCpfController.text) : null,
        'acompanhante_telefone': acompanhante
            ? _sanitizeText(acompanhanteTelefoneController.text)
            : null,
      };

      if (widget.isEdit) {
        await service.updateAgenda(widget.idAgenda!, payload);
      } else {
        await service.createAgenda(payload);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } on DioException catch (error) {
      final data = error.response?.data;
      final message = data is Map<String, dynamic>
          ? data['message']?.toString() ?? 'Erro ao salvar agenda'
          : 'Erro ao salvar agenda';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  @override
   @override
  Widget build(BuildContext context) {
    final data = formData;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Editar agenda TFD' : 'Nova agenda TFD'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: TfdPageBackground(
        child: TfdPageContainer(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : data == null
                  ? const TfdEmptyState(
                      icon: Icons.data_thresholding_outlined,
                      title: 'Formulário indisponível',
                      message:
                          'Não foi possível carregar as opções necessárias para montar a agenda.',
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          TfdHeroCard(
                            title: widget.isEdit
                                ? 'Editar agenda TFD'
                                : 'Nova agenda TFD',
                            subtitle:
                                'Preencha a programação de saída, transporte, contato e apoio ao paciente em um formulário adaptado para telas maiores e menores.',
                            icon: Icons.edit_calendar_outlined,
                            trailing: ElevatedButton.icon(
                              onPressed: saving ? null : salvar,
                              icon: saving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.save_outlined),
                              label: Text(
                                widget.isEdit ? 'Atualizar' : 'Salvar agenda',
                              ),
                            ),
                          ),
                                                    const SizedBox(height: 20),
                          TfdSectionCard(
                            title: 'Vínculos da viagem',
                            child: Column(
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  child: DropdownButtonFormField<int>(
                                    value: idTfdFila,
                                    decoration: const InputDecoration(
                                      labelText: 'Fila vinculada',
                                    ),
                                    items: _dropdownItems(data.fila),
                                    onChanged: (value) {
                                      setState(() => idTfdFila = value);
                                    },
                                  ),
                                ),
                                const SizedBox(height: 16),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final isDesktop = constraints.maxWidth >= 700;

                                    if (isDesktop) {
                                      return Row(
                                        children: [
                                          Expanded(
                                            child: DropdownButtonFormField<int>(
                                              value: idCadVeiculo,
                                              decoration: const InputDecoration(
                                                labelText: 'Veículo *',
                                              ),
                                              items: _dropdownItems(data.veiculos),
                                              onChanged: (value) {
                                                setState(() => idCadVeiculo = value);
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: DropdownButtonFormField<int>(
                                              value: idCadDestino,
                                              decoration: const InputDecoration(
                                                labelText: 'Destino *',
                                              ),
                                              items: _dropdownItems(data.destinos),
                                              onChanged: (value) {
                                                setState(() => idCadDestino = value);
                                              },
                                            ),
                                          ),
                                        ],
                                      );
                                    }

                                    return Column(
                                      children: [
                                        SizedBox(
                                          width: double.infinity,
                                          child: DropdownButtonFormField<int>(
                                            value: idCadVeiculo,
                                            decoration: const InputDecoration(
                                              labelText: 'Veículo *',
                                            ),
                                            items: _dropdownItems(data.veiculos),
                                            onChanged: (value) {
                                              setState(() => idCadVeiculo = value);
                                            },
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        SizedBox(
                                          width: double.infinity,
                                          child: DropdownButtonFormField<int>(
                                            value: idCadDestino,
                                            decoration: const InputDecoration(
                                              labelText: 'Destino *',
                                            ),
                                            items: _dropdownItems(data.destinos),
                                            onChanged: (value) {
                                              setState(() => idCadDestino = value);
                                            },
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          TfdSectionCard(
                            title: 'Programação da viagem',
                            child: TfdResponsiveWrap(
                              children: [
                                DropdownButtonFormField<String>(
                                  value: tipoVaga,
                                  decoration: const InputDecoration(
                                    labelText: 'Tipo de vaga *',
                                  ),
                                  items: _stringItems(data.tipoVagaOptions),
                                  onChanged: (value) {
                                    setState(() => tipoVaga = value);
                                  },
                                ),
                                DropdownButtonFormField<String>(
                                  value: motivoDaViagem,
                                  decoration: const InputDecoration(
                                    labelText: 'Motivo da viagem *',
                                  ),
                                  items:
                                      _stringItems(data.motivoViagemOptions),
                                  onChanged: (value) {
                                    setState(() => motivoDaViagem = value);
                                  },
                                ),
                                DropdownButtonFormField<int>(
                                  value: situacao,
                                  decoration: const InputDecoration(
                                    labelText: 'Situação',
                                  ),
                                  items: _dropdownItems(data.situacaoOptions),
                                  onChanged: (value) {
                                    setState(() => situacao = value);
                                  },
                                ),
                                TextField(
                                  controller: dataSaidaController,
                                  readOnly: true,
                                  onTap: () => _pickDate(dataSaidaController),
                                  decoration: const InputDecoration(
                                    labelText: 'Data de saída *',
                                    suffixIcon:
                                        Icon(Icons.calendar_today_outlined),
                                  ),
                                ),
                                TextField(
                                  controller: horaSaidaController,
                                  readOnly: true,
                                  onTap: () => _pickTime(horaSaidaController),
                                  decoration: const InputDecoration(
                                    labelText: 'Hora de saída *',
                                    suffixIcon:
                                        Icon(Icons.access_time_outlined),
                                  ),
                                ),
                                TextField(
                                  controller: dataRetornoController,
                                  readOnly: true,
                                  onTap: () => _pickDate(dataRetornoController),
                                  decoration: const InputDecoration(
                                    labelText: 'Data de retorno',
                                    suffixIcon:
                                        Icon(Icons.calendar_today_outlined),
                                  ),
                                ),
                                TextField(
                                  controller: horaRetornoController,
                                  readOnly: true,
                                  onTap: () => _pickTime(horaRetornoController),
                                  decoration: const InputDecoration(
                                    labelText: 'Hora de retorno',
                                    suffixIcon:
                                        Icon(Icons.access_time_outlined),
                                  ),
                                ),
                                if (data.requiresCidadeOrigem)
                                  TextField(
                                    controller: cidadeOrigemController,
                                    decoration: const InputDecoration(
                                      labelText: 'Cidade de origem',
                                    ),
                                  ),
                                if (data.requiresCidadeDestino)
                                  TextField(
                                    controller: cidadeDestinoController,
                                    decoration: const InputDecoration(
                                      labelText: 'Cidade de destino',
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          TfdSectionCard(
                            title: 'Espera e contato',
                            child: TfdResponsiveWrap(
                              children: [
                                TextField(
                                  controller: localEsperaController,
                                  decoration: const InputDecoration(
                                    labelText: 'Local de espera *',
                                  ),
                                ),
                                TextField(
                                  controller: horaEsperaController,
                                  readOnly: true,
                                  onTap: () => _pickTime(horaEsperaController),
                                  decoration: const InputDecoration(
                                    labelText: 'Hora de espera *',
                                    suffixIcon:
                                        Icon(Icons.access_time_outlined),
                                  ),
                                ),
                                TextField(
                                  controller: pontoReferenciaController,
                                  decoration: const InputDecoration(
                                    labelText: 'Ponto de referência',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          TfdSectionCard(
                            title: 'Acompanhante e status',
                            child: Column(
                              children: [
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: statusAgenda,
                                  onChanged: (value) {
                                    setState(() => statusAgenda = value);
                                  },
                                  title: const Text('Agenda ativa'),
                                  subtitle: const Text(
                                    'Desative caso a viagem não deva ocupar vaga.',
                                  ),
                                ),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: acompanhante,
                                  onChanged: (value) {
                                    setState(() => acompanhante = value);
                                  },
                                  title: const Text('Possui acompanhante'),
                                  subtitle: const Text(
                                    'Quando ativado, os dados de apoio ficam disponíveis abaixo.',
                                  ),
                                ),
                                if (acompanhante) ...[
                                  const SizedBox(height: 10),
                                  TfdResponsiveWrap(
                                    children: [
                                      TextField(
                                        controller: acompanhanteNomeController,
                                        decoration: const InputDecoration(
                                          labelText: 'Nome do acompanhante',
                                        ),
                                      ),
                                      TextField(
                                        controller: acompanhanteCpfController,
                                        decoration: const InputDecoration(
                                          labelText: 'CPF do acompanhante',
                                        ),
                                      ),
                                      TextField(
                                        controller:
                                            acompanhanteTelefoneController,
                                        decoration: const InputDecoration(
                                          labelText:
                                              'Telefone do acompanhante',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          TfdSectionCard(
                            title: 'ANOTAÇÃO',
                            child: SizedBox(
                              width: double.infinity,
                              child: TextField(
                                controller: observacaoViagemController,
                                maxLines: 4,
                                decoration: const InputDecoration(
                                  labelText: 'Observação para viagem',
                                  alignLabelWithHint: true,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: saving ? null : salvar,
                              icon: saving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.save_outlined),
                              label: Text(
                                widget.isEdit
                                    ? 'Atualizar agenda'
                                    : 'Salvar agenda',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }
}
