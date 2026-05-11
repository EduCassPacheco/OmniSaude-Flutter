import 'package:flutter/material.dart';
import '../../models/motorista_model.dart';
import '../../services/cadastros_service.dart';
import 'package:flutter/services.dart';

class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (text.length > 8) {
      text = text.substring(0, 8);
    }

    var formatted = '';

    for (var i = 0; i < text.length; i++) {
      if (i == 2 || i == 4) {
        formatted += '/';
      }
      formatted += text[i];
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

String? dataBrParaIso(String value) {
  if (value.trim().isEmpty) return null;

  final partes = value.split('/');

  if (partes.length != 3) return null;

  final dia = partes[0];
  final mes = partes[1];
  final ano = partes[2];

  if (dia.length != 2 || mes.length != 2 || ano.length != 4) {
    return null;
  }

  return '$ano-$mes-$dia';
}

String dataIsoParaBr(String? value) {
  if (value == null || value.isEmpty) return '';

  final data = value.split('T').first;
  final partes = data.split('-');

  if (partes.length != 3) return value;

  return '${partes[2]}/${partes[1]}/${partes[0]}';
}

class MotoristaFormPage extends StatefulWidget {
  final MotoristaModel? model;

  const MotoristaFormPage({super.key, this.model});

  @override
  State<MotoristaFormPage> createState() => _MotoristaFormPageState();
}

class _MotoristaFormPageState extends State<MotoristaFormPage> {
  final formKey = GlobalKey<FormState>();
  final service = CadastrosService();

  late TextEditingController cnhRegistroController;
  late TextEditingController cnhValidadeController;
  late TextEditingController cnhPrimeiraHabilitacaoController;
  late TextEditingController cnhCategoriaController;
  late TextEditingController cnhEmissaoController;
  List<dynamic> sexos = [];
  List<Map<String, dynamic>> cidadaos = [];

  int? idCadSexo;
  int? idCadCidadao;

  String? cidadaoNome;

  bool salvando = false;
  Future<void> carregarContexto() async {
    try {
      final data = await service.getMotoristaContext();

      setState(() {
        sexos = data['sexos'] ?? [];
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> buscarCidadaos(String busca) async {
    try {
      final data = await service.buscarCidadaos(busca);

      setState(() {
        cidadaos = data.cast<Map<String, dynamic>>();
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  void initState() {
    super.initState();
    final m = widget.model;

    cnhRegistroController = TextEditingController(text: m?.cnhRegistro ?? '');
    cnhValidadeController = TextEditingController(
      text: dataIsoParaBr(m?.cnhValidade),
    );

    cnhPrimeiraHabilitacaoController = TextEditingController(
      text: dataIsoParaBr(m?.cnhPrimeiraHabilitacao),
    );

    cnhEmissaoController = TextEditingController(
      text: dataIsoParaBr(m?.cnhEmissao),
    );
    cnhCategoriaController = TextEditingController(text: m?.cnhCategoria ?? '');
    idCadSexo = m?.idCadSexo;
    idCadCidadao = m?.idCadCidadao;

    carregarContexto();
  }

  Future<void> salvar() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => salvando = true);

    try {
      final model = MotoristaModel(
        id: widget.model?.id,
        cnhRegistro: cnhRegistroController.text.trim(),
        cnhValidade: dataBrParaIso(cnhValidadeController.text.trim()) ?? '',
        cnhPrimeiraHabilitacao:
            dataBrParaIso(cnhPrimeiraHabilitacaoController.text.trim()) ?? '',
        cnhEmissao: dataBrParaIso(cnhEmissaoController.text.trim()) ?? '',
        cnhCategoria: cnhCategoriaController.text.trim(),
        idCadSexo: idCadSexo ?? 0,
        idCadCidadao: idCadCidadao,
      );

      if (widget.model == null) {
        await service.createMotorista(model);
      } else {
        await service.updateMotorista(widget.model!.id!, model);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Salvo com sucesso')));
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }

    if (mounted) setState(() => salvando = false);
  }

  Widget field(
    String label,
    TextEditingController controller, {
    bool required = false,
    List<TextInputFormatter>? inputFormatters,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      inputFormatters: inputFormatters,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label),
      validator: required
          ? (value) => (value == null || value.trim().isEmpty)
                ? 'Campo obrigatório'
                : null
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.model == null ? 'Novo Motorista' : 'Editar Motorista',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: isMobile ? double.infinity : 220,
                child: field(
                  'Registro CNH',
                  cnhRegistroController,
                  required: true,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: field(
                  'Validade CNH',
                  cnhValidadeController,
                  required: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [DateInputFormatter()],
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 220,
                child: field(
                  'Primeira habilitação',
                  cnhPrimeiraHabilitacaoController,
                  required: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [DateInputFormatter()],
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: field(
                  'Categoria CNH',
                  cnhCategoriaController,
                  required: true,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: field(
                  'Emissão CNH',
                  cnhEmissaoController,
                  required: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [DateInputFormatter()],
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 220,
                child: DropdownButtonFormField<int>(
                  value: idCadSexo,
                  decoration: const InputDecoration(labelText: 'Sexo'),
                  items: sexos.map((sexo) {
                    return DropdownMenuItem<int>(
                      value: int.tryParse(sexo['id'].toString()),
                      child: Text(sexo['no_sexo'].toString()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      idCadSexo = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Selecione o sexo';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 350,
                child: Autocomplete<Map<String, dynamic>>(
                  displayStringForOption: (option) =>
                      option['nome']?.toString() ?? '',
                  optionsBuilder: (textEditingValue) async {
                    if (textEditingValue.text.length < 3) {
                      return const Iterable<Map<String, dynamic>>.empty();
                    }

                    await buscarCidadaos(textEditingValue.text);

                    return cidadaos.cast<Map<String, dynamic>>();
                  },
                  onSelected: (option) {
                    setState(() {
                      idCadCidadao = int.tryParse(option['id'].toString());
                      cidadaoNome = option['nome']?.toString();
                    });
                  },
                  fieldViewBuilder:
                      (context, controller, focusNode, onFieldSubmitted) {
                        if (cidadaoNome != null && controller.text.isEmpty) {
                          controller.text = cidadaoNome!;
                        }

                        return TextFormField(
                          controller: controller,
                          focusNode: focusNode,
                          decoration: const InputDecoration(
                            labelText: 'Cidadão',
                            hintText: 'Digite nome, CPF ou CNS',
                          ),
                        );
                      },
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: salvando ? null : salvar,
                  icon: const Icon(Icons.save),
                  label: Text(salvando ? 'Salvando...' : 'Salvar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
