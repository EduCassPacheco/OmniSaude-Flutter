import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../models/tfd_simple_option_model.dart';
import '../../services/tfd_service.dart';

class TfdFilaCreatePage extends StatefulWidget {
  final String? doc;
  final int? idFila;

  const TfdFilaCreatePage({super.key, this.doc, this.idFila});

  bool get isEdit => idFila != null;

  @override
  State<TfdFilaCreatePage> createState() => _TfdFilaCreatePageState();
}

class _TfdFilaCreatePageState extends State<TfdFilaCreatePage> {
  late final TfdService service;

  bool loading = true;
  bool saving = false;

  Map<String, dynamic> cidadao = {};
  Map<String, dynamic> detalheFila = {};

  List<TfdSimpleOptionModel> especialidades = [];
  List<TfdSimpleOptionModel> cidades = [];
  List<TfdSimpleOptionModel> prioridadesLegais = [];
  List<TfdSimpleOptionModel> tiposSaida = [];

  final nomeController = TextEditingController();
  final nomeSocialController = TextEditingController();
  final nomeMaeController = TextEditingController();
  final nomePaiController = TextEditingController();
  final cpfController = TextEditingController();
  final cnsController = TextEditingController();
  final rgController = TextEditingController();
  final telefoneController = TextEditingController();
  final logradouroController = TextEditingController();
  final cepController = TextEditingController();
  final bairroController = TextEditingController();
  final dataNascimentoController = TextEditingController();
  final observacaoController = TextEditingController();

  int? idCadSexo;
  int? idCadCidade;
  int? idCadEstadoCivil;
  int? idCadEscolaridade;
  int? idCadRacaCor;
  int? idCadCbo;

  int? idCadEspecialidade;
  int? idCadCidadeSolicitante;
  int? idCadPrioridadeLegal;
  int? idCadTipoSaida;
  int? status = 1;
  int? autorizacao;

  final dataEntradaController = TextEditingController();
  final dataSaidaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    service = TfdService();
    carregarTela();
  }

  @override
  void dispose() {
    nomeController.dispose();
    nomeSocialController.dispose();
    nomeMaeController.dispose();
    nomePaiController.dispose();
    cpfController.dispose();
    cnsController.dispose();
    rgController.dispose();
    telefoneController.dispose();
    logradouroController.dispose();
    cepController.dispose();
    bairroController.dispose();
    dataNascimentoController.dispose();
    observacaoController.dispose();
    dataEntradaController.dispose();
    dataSaidaController.dispose();
    super.dispose();
  }

  Future<void> carregarTela() async {
    try {
      setState(() => loading = true);

      final formData = await service.getFilaFormData();

      especialidades = formData['especialidades'] ?? [];
      cidades = formData['cidades'] ?? [];
      prioridadesLegais = formData['prioridadesLegais'] ?? [];
      tiposSaida = formData['tiposSaida'] ?? [];

      if (widget.isEdit) {
        final data = await service.getFilaDetalhe(widget.idFila!);
        detalheFila = Map<String, dynamic>.from(data);
        cidadao = Map<String, dynamic>.from(data);
        _preencherCamposEdicao();
      } else {
        final cidadaoData = await service.getCidadaoByDoc(widget.doc ?? '');
        cidadao = Map<String, dynamic>.from(cidadaoData['cidadao'] ?? {});
        _preencherCamposCidadao();
      }
    } catch (e) {
      if (!mounted) return;
      mostrarErro('Erro ao carregar formulário');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void _preencherCamposCidadao() {
    nomeController.text = cidadao['nome']?.toString() ?? '';
    nomeSocialController.text = cidadao['nome_social']?.toString() ?? '';
    nomeMaeController.text = cidadao['nome_mae']?.toString() ?? '';
    nomePaiController.text = cidadao['nome_pai']?.toString() ?? '';
    cpfController.text = cidadao['cpf']?.toString() ?? '';
    cnsController.text = cidadao['cns']?.toString() ?? '';
    rgController.text = cidadao['rg']?.toString() ?? '';
    telefoneController.text = cidadao['telefone_contato']?.toString() ?? '';
    logradouroController.text = cidadao['logradouro']?.toString() ?? '';
    cepController.text = cidadao['cep']?.toString() ?? '';
    bairroController.text = cidadao['bairro']?.toString() ?? '';
    dataNascimentoController.text = _formatarDataBrasil(
      cidadao['data_nascimento'],
    );
    observacaoController.text = cidadao['observacao']?.toString() ?? '';

    idCadSexo = _toInt(cidadao['id_cad_sexo']);
    idCadCidade = _valueIfExists(cidades, _toInt(cidadao['id_cad_cidade']));
    idCadEstadoCivil = _toInt(cidadao['id_cad_estado_civil']);
    idCadEscolaridade = _toInt(cidadao['id_cad_escolaridade']);
    idCadRacaCor = _toInt(cidadao['id_cad_raca_cor']);
    idCadCbo = _toInt(cidadao['id_cad_cbo']);
  }

  void _preencherCamposEdicao() {
    _preencherCamposCidadao();

    idCadEspecialidade = _valueIfExists(
      especialidades,
      _toInt(detalheFila['id_cad_especialidade']),
    );
    idCadCidadeSolicitante = _valueIfExists(
      cidades,
      _toInt(detalheFila['id_cad_cidade_solicitante']),
    );
    idCadPrioridadeLegal = _valueIfExists(
      prioridadesLegais,
      _toInt(detalheFila['id_cad_prioridade_legal']),
    );
    idCadTipoSaida = _valueIfExists(
      tiposSaida,
      _toInt(detalheFila['id_cad_tipo_saida']),
    );
    status = _toInt(detalheFila['status']) ?? 1;
    autorizacao = _toInt(detalheFila['autorizacao']);

    dataEntradaController.text = _formatarDataBrasil(
      detalheFila['data_entrada'],
    );
    dataSaidaController.text = _formatarDataBrasil(detalheFila['data_saida']);
  }

  int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  int? _valueIfExists(List<TfdSimpleOptionModel> lista, int? value) {
    if (value == null) return null;
    return lista.any((item) => _toInt(item.value) == value) ? value : null;
  }

  String _doisDigitos(int n) => n.toString().padLeft(2, '0');

  String _formatarDataBrasil(dynamic value) {
    if (value == null) return '';
    final texto = value.toString().trim();
    if (texto.isEmpty) return '';

    try {
      final data = DateTime.parse(texto);
      return '${_doisDigitos(data.day)}/${_doisDigitos(data.month)}/${data.year}';
    } catch (_) {
      return texto;
    }
  }

  String? _dataBrasilParaApi(String texto) {
    final valor = texto.trim();
    if (valor.isEmpty) return null;

    try {
      final partes = valor.split('/');
      if (partes.length != 3) return valor;

      final dia = int.parse(partes[0]);
      final mes = int.parse(partes[1]);
      final ano = int.parse(partes[2]);

      final data = DateTime(ano, mes, dia);

      return '${data.year}-${_doisDigitos(data.month)}-${_doisDigitos(data.day)}';
    } catch (_) {
      return valor;
    }
  }

  Future<void> _selecionarData(TextEditingController controller) async {
    DateTime initialDate = DateTime.now();

    try {
      if (controller.text.trim().isNotEmpty) {
        final partes = controller.text.split('/');
        if (partes.length == 3) {
          initialDate = DateTime(
            int.parse(partes[2]),
            int.parse(partes[1]),
            int.parse(partes[0]),
          );
        }
      }
    } catch (_) {}

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      controller.text =
          '${_doisDigitos(picked.day)}/${_doisDigitos(picked.month)}/${picked.year}';
    }
  }

  List<DropdownMenuItem<int>> montarItens(List<TfdSimpleOptionModel> lista) {
    return lista
        .where(
          (item) => _toInt(item.value) != null && item.label.trim().isNotEmpty,
        )
        .map(
          (item) => DropdownMenuItem<int>(
            value: _toInt(item.value)!,
            child: Text(item.label, overflow: TextOverflow.ellipsis),
          ),
        )
        .toList();
  }

  Widget _campo({required Widget child, int mobile = 1, int desktop = 1}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return child;
      },
    );
  }

  Widget _buildResponsiveFields(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;
        final isTablet =
            constraints.maxWidth >= 600 && constraints.maxWidth < 900;
        final columns = isDesktop ? 2 : (isTablet ? 2 : 1);
        final spacing = 16.0;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: children.map((child) {
            return SizedBox(
              width: columns == 1 ? constraints.maxWidth : itemWidth,
              child: child,
            );
          }).toList(),
        );
      },
    );
  }

  Future<void> salvar() async {
    if (nomeController.text.trim().isEmpty) {
      mostrarErro('Informe o nome do cidadão');
      return;
    }

    if (cpfController.text.trim().isEmpty &&
        cnsController.text.trim().isEmpty) {
      mostrarErro('Informe CPF ou CNS');
      return;
    }

    try {
      setState(() => saving = true);

      final cidadaoPayload = {
        'nome': nomeController.text.trim(),
        'nome_social': nomeSocialController.text.trim(),
        'nome_mae': nomeMaeController.text.trim(),
        'nome_pai': nomePaiController.text.trim(),
        'cpf': cpfController.text.trim(),
        'cns': cnsController.text.trim(),
        'rg': rgController.text.trim(),
        'telefone_contato': telefoneController.text.trim(),
        'logradouro': logradouroController.text.trim(),
        'cep': cepController.text.trim(),
        'bairro': bairroController.text.trim(),
        'data_nascimento': _dataBrasilParaApi(dataNascimentoController.text),
        'observacao': observacaoController.text.trim(),
        'id_cad_sexo': idCadSexo,
        'id_cad_cidade': idCadCidade,
        'id_cad_estado_civil': idCadEstadoCivil,
        'id_cad_escolaridade': idCadEscolaridade,
        'id_cad_raca_cor': idCadRacaCor,
        'id_cad_cbo': idCadCbo,
      };

      final filaPayload = {
        'id_cad_especialidade': idCadEspecialidade,
        'id_cad_cidade': idCadCidade,
        'id_cad_cidade_solicitante': idCadCidadeSolicitante,
        'id_cad_prioridade_legal': idCadPrioridadeLegal,
        'id_cad_tipo_saida': idCadTipoSaida,
        'data_entrada': _dataBrasilParaApi(dataEntradaController.text),
        'data_saida': _dataBrasilParaApi(dataSaidaController.text),
        'status': status,
        'autorizacao': autorizacao,
      };

      if (widget.isEdit) {
        await service.updateFilaComCidadao(
          idFila: widget.idFila!,
          cidadao: cidadaoPayload,
          fila: filaPayload,
        );
      } else {
        await service.createFilaComCidadao(
          cidadao: cidadaoPayload,
          fila: filaPayload,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEdit
                ? 'Registro atualizado com sucesso'
                : 'Registro salvo com sucesso',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } on DioException catch (e) {
      String mensagem = 'Erro ao salvar registro';
      final data = e.response?.data;

      if (data is Map<String, dynamic>) {
        mensagem = data['message']?.toString() ?? mensagem;
      } else if (data is String && data.trim().isNotEmpty) {
        mensagem = data;
      }

      mostrarErro(mensagem);
    } catch (e) {
      mostrarErro('Erro ao salvar registro');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  void mostrarErro(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  Widget _sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _cardSection({required String title, required List<Widget> fields}) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [_sectionTitle(title), _buildResponsiveFields(fields)],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itensCidades = montarItens(cidades);
    final itensEspecialidades = montarItens(especialidades);
    final itensPrioridades = montarItens(prioridadesLegais);
    final itensTiposSaida = montarItens(tiposSaida);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEdit ? 'Editar registro TFD' : 'Novo registro TFD',
        ),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _cardSection(
                        title: 'Dados do Cidadão',
                        fields: [
                          TextField(
                            controller: nomeController,
                            decoration: const InputDecoration(
                              labelText: 'Nome *',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          TextField(
                            controller: nomeSocialController,
                            decoration: const InputDecoration(
                              labelText: 'Nome Social',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          TextField(
                            controller: nomeMaeController,
                            decoration: const InputDecoration(
                              labelText: 'Nome da Mãe',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          TextField(
                            controller: nomePaiController,
                            decoration: const InputDecoration(
                              labelText: 'Nome do Pai',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          TextField(
                            controller: cpfController,
                            decoration: const InputDecoration(
                              labelText: 'CPF',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          TextField(
                            controller: cnsController,
                            decoration: const InputDecoration(
                              labelText: 'CNS',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          TextField(
                            controller: rgController,
                            decoration: const InputDecoration(
                              labelText: 'RG',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          TextField(
                            controller: telefoneController,
                            decoration: const InputDecoration(
                              labelText: 'Telefone',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          TextField(
                            controller: dataNascimentoController,
                            readOnly: true,
                            onTap: () =>
                                _selecionarData(dataNascimentoController),
                            decoration: const InputDecoration(
                              labelText: 'Data Nascimento',
                              hintText: 'dd/MM/yyyy',
                              border: OutlineInputBorder(),
                              suffixIcon: Icon(Icons.calendar_today),
                            ),
                          ),
                          TextField(
                            controller: bairroController,
                            decoration: const InputDecoration(
                              labelText: 'Bairro',
                              border: OutlineInputBorder(),
                            ),
                          ),

                          TextField(
                            controller: cepController,
                            decoration: const InputDecoration(
                              labelText: 'CEP',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          DropdownButtonFormField<int>(
                            isExpanded: true,
                            value: _valueIfExists(cidades, idCadCidade),
                            decoration: const InputDecoration(
                              labelText: 'Cidade',
                              border: OutlineInputBorder(),
                            ),
                            items: itensCidades,
                            onChanged: (value) {
                              setState(() {
                                idCadCidade = value;
                              });
                            },
                          ),

                          TextField(
                            controller: logradouroController,
                            decoration: const InputDecoration(
                              labelText: 'Logradouro',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _cardSection(
                        title: 'Dados da Fila',
                        fields: [
                          DropdownButtonFormField<int>(
                            isExpanded: true,
                            value: _valueIfExists(
                              especialidades,
                              idCadEspecialidade,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Especialidade',
                              border: OutlineInputBorder(),
                            ),
                            items: itensEspecialidades,
                            onChanged: (value) {
                              setState(() {
                                idCadEspecialidade = value;
                              });
                            },
                          ),
                          DropdownButtonFormField<int>(
                            isExpanded: true,
                            value: _valueIfExists(
                              cidades,
                              idCadCidadeSolicitante,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Cidade Solicitante',
                              border: OutlineInputBorder(),
                            ),
                            items: itensCidades,
                            onChanged: (value) {
                              setState(() {
                                idCadCidadeSolicitante = value;
                              });
                            },
                          ),
                          DropdownButtonFormField<int>(
                            isExpanded: true,
                            value: _valueIfExists(
                              prioridadesLegais,
                              idCadPrioridadeLegal,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Prioridade Legal',
                              border: OutlineInputBorder(),
                            ),
                            items: itensPrioridades,
                            onChanged: (value) {
                              setState(() {
                                idCadPrioridadeLegal = value;
                              });
                            },
                          ),
                          DropdownButtonFormField<int>(
                            isExpanded: true,
                            value: _valueIfExists(tiposSaida, idCadTipoSaida),
                            decoration: const InputDecoration(
                              labelText: 'Tipo de Saída',
                              border: OutlineInputBorder(),
                            ),
                            items: itensTiposSaida,
                            onChanged: (value) {
                              setState(() {
                                idCadTipoSaida = value;
                              });
                            },
                          ),
                          TextField(
                            controller: dataEntradaController,
                            readOnly: true,
                            onTap: () => _selecionarData(dataEntradaController),
                            decoration: const InputDecoration(
                              labelText: 'Data Entrada',
                              hintText: 'dd/MM/yyyy',
                              border: OutlineInputBorder(),
                              suffixIcon: Icon(Icons.calendar_today),
                            ),
                          ),
                          TextField(
                            controller: dataSaidaController,
                            readOnly: true,
                            onTap: () => _selecionarData(dataSaidaController),
                            decoration: const InputDecoration(
                              labelText: 'Data Saída',
                              hintText: 'dd/MM/yyyy',
                              border: OutlineInputBorder(),
                              suffixIcon: Icon(Icons.calendar_today),
                            ),
                          ),
                          DropdownButtonFormField<int>(
                            isExpanded: true,
                            value: status,
                            decoration: const InputDecoration(
                              labelText: 'Status',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 1,
                                child: Text('Na fila'),
                              ),
                              DropdownMenuItem(
                                value: 2,
                                child: Text('Em andamento'),
                              ),
                              DropdownMenuItem(
                                value: 3,
                                child: Text('Finalizado'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                status = value;
                              });
                            },
                          ),
                          TextField(
                            keyboardType: TextInputType.number,
                            controller: TextEditingController(
                              text: autorizacao?.toString() ?? '',
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Autorização',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              autorizacao = int.tryParse(value);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: saving ? null : salvar,
                          icon: saving
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(widget.isEdit ? Icons.save : Icons.add),
                          label: Text(widget.isEdit ? 'Atualizar' : 'Salvar'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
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
