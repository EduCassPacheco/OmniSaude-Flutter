import 'package:flutter/material.dart';
import '../../models/veiculo_model.dart';
import '../../services/cadastros_service.dart';

class VeiculoFormPage extends StatefulWidget {
  final VeiculoModel? model;

  const VeiculoFormPage({super.key, this.model});

  @override
  State<VeiculoFormPage> createState() => _VeiculoFormPageState();
}

class _VeiculoFormPageState extends State<VeiculoFormPage> {
  final formKey = GlobalKey<FormState>();
  final service = CadastrosService();

  late TextEditingController modeloController;
  late TextEditingController marcaController;
  late TextEditingController placaController;
  late TextEditingController anoController;
  late TextEditingController chassiController;
  late TextEditingController kmAnteriorController;
  late TextEditingController dataTrocaOleoController;
  late TextEditingController kmTrocaOleoController;
  String? tipoVeiculo;
  late TextEditingController quantidadeVagaController;
  late TextEditingController codigoCarroController;

  bool status = true;
  bool salvando = false;

  @override
  void initState() {
    super.initState();
    final m = widget.model;
    

    modeloController = TextEditingController(text: m?.modelo ?? '');
    marcaController = TextEditingController(text: m?.marca ?? '');
    placaController = TextEditingController(text: m?.placa ?? '');
    anoController = TextEditingController(text: m?.ano ?? '');
    chassiController = TextEditingController(text: m?.chassi ?? '');
    kmAnteriorController = TextEditingController(
      text: m?.quilometragemAnterior?.toString() ?? '',
    );
    dataTrocaOleoController = TextEditingController(
      text: m?.dataTrocaOleo ?? '',
    );
    kmTrocaOleoController = TextEditingController(
      text: m?.kmRodadosTrocaOleo?.toString() ?? '',
    );
    tipoVeiculo = m?.tipoVeiculo;
    quantidadeVagaController = TextEditingController(
      text: m?.quantidadeVaga.toString() ?? '',
    );
    codigoCarroController = TextEditingController(text: m?.codigoCarro ?? '');
    status = m?.status ?? true;
  }

  Future<void> salvar() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => salvando = true);

    try {
      final model = VeiculoModel(
        id: widget.model?.id,
        modelo: modeloController.text.trim(),
        marca: marcaController.text.trim(),
        placa: placaController.text.trim().isEmpty
            ? null
            : placaController.text.trim(),
        ano: anoController.text.trim(),
        chassi: chassiController.text.trim().isEmpty
            ? null
            : chassiController.text.trim(),
        quilometragemAnterior: kmAnteriorController.text.trim().isEmpty
            ? null
            : double.tryParse(kmAnteriorController.text.trim()),
        dataTrocaOleo: dataTrocaOleoController.text.trim().isEmpty
            ? null
            : dataTrocaOleoController.text.trim(),
        kmRodadosTrocaOleo: kmTrocaOleoController.text.trim().isEmpty
            ? null
            : int.tryParse(kmTrocaOleoController.text.trim()),
       tipoVeiculo: tipoVeiculo,
        quantidadeVaga: int.tryParse(quantidadeVagaController.text.trim()) ?? 0,
        codigoCarro: codigoCarroController.text.trim().isEmpty
            ? null
            : codigoCarroController.text.trim(),
        status: status,
      );

      if (widget.model == null) {
        await service.createVeiculo(model);
      } else {
        await service.updateVeiculo(widget.model!.id!, model);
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
  }) {
    return TextFormField(
      controller: controller,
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
        title: Text(widget.model == null ? 'Novo Veículo' : 'Editar Veículo'),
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
                width: isMobile ? double.infinity : 250,
                child: field('Modelo', modeloController, required: true),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 250,
                child: field('Marca', marcaController, required: true),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: field('Placa', placaController),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 120,
                child: field('Ano', anoController, required: true),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 250,
                child: field('Chassi', chassiController),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: field('Quilometragem anterior', kmAnteriorController),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: field('Data troca óleo', dataTrocaOleoController),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: field('KM troca óleo', kmTrocaOleoController),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 220,
                child: DropdownButtonFormField<String>(
                  value: tipoVeiculo,
                  decoration: const InputDecoration(labelText: 'Tipo veículo'),
                  items: const [
                    DropdownMenuItem(
                      value: 'CARRO BAIXO',
                      child: Text('CARRO BAIXO'),
                    ),
                    DropdownMenuItem(
                      value: 'CARRO ALTO',
                      child: Text('CARRO ALTO'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      tipoVeiculo = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Selecione o tipo';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: field(
                  'Quantidade vaga',
                  quantidadeVagaController,
                  required: true,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: field('Código carro', codigoCarroController),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 220,
                child: SwitchListTile(
                  title: const Text('Ativo'),
                  value: status,
                  onChanged: (v) => setState(() => status = v),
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
