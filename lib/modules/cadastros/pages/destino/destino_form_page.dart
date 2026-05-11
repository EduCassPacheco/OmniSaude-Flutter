import 'package:flutter/material.dart';
import '../../models/destino_model.dart';
import '../../services/cadastros_service.dart';

class DestinoFormPage extends StatefulWidget {
  final DestinoModel? model;

  const DestinoFormPage({super.key, this.model});

  @override
  State<DestinoFormPage> createState() => _DestinoFormPageState();
}

class _DestinoFormPageState extends State<DestinoFormPage> {
  final formKey = GlobalKey<FormState>();
  final service = CadastrosService();

  late TextEditingController cnesController;
  late TextEditingController descricaoController;
  late TextEditingController enderecoController;
  late TextEditingController bairroController;
  late TextEditingController cepController;
  late TextEditingController cidadeController;
  late TextEditingController latitudeController;
  late TextEditingController longitudeController;
  late TextEditingController telefonesController;

  bool salvando = false;

  @override
  void initState() {
    super.initState();
    final m = widget.model;

    cnesController = TextEditingController(text: m?.cnes ?? '');
    descricaoController = TextEditingController(text: m?.descricao ?? '');
    enderecoController = TextEditingController(text: m?.endereco ?? '');
    bairroController = TextEditingController(text: m?.bairro ?? '');
    cepController = TextEditingController(text: m?.cep ?? '');
    cidadeController = TextEditingController(text: m?.idCadCidade ?? '');
    latitudeController = TextEditingController(text: m?.latitude ?? '');
    longitudeController = TextEditingController(text: m?.longitude ?? '');
    telefonesController = TextEditingController(text: m?.telefones ?? '');
  }

  Future<void> salvar() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => salvando = true);

    try {
      final model = DestinoModel(
        id: widget.model?.id,
        cnes: cnesController.text.trim(),
        descricao: descricaoController.text.trim(),
        endereco: enderecoController.text.trim(),
        bairro: bairroController.text.trim(),
        cep: cepController.text.trim().isEmpty ? null : cepController.text.trim(),
        idCadCidade: cidadeController.text.trim(),
        latitude: latitudeController.text.trim().isEmpty ? null : latitudeController.text.trim(),
        longitude: longitudeController.text.trim().isEmpty ? null : longitudeController.text.trim(),
        telefones: telefonesController.text.trim(),
      );

      if (widget.model == null) {
        await service.createDestino(model);
      } else {
        await service.updateDestino(widget.model!.id!, model);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Salvo com sucesso')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    if (mounted) setState(() => salvando = false);
  }

  Widget field(String label, TextEditingController controller,
      {bool required = false}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      validator: required
          ? (value) =>
              (value == null || value.trim().isEmpty) ? 'Campo obrigatório' : null
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.model == null ? 'Novo Destino' : 'Editar Destino'),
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
              SizedBox(width: isMobile ? double.infinity : 250, child: field('CNES', cnesController, required: true)),
              SizedBox(width: isMobile ? double.infinity : 400, child: field('Descrição', descricaoController, required: true)),
              SizedBox(width: isMobile ? double.infinity : 500, child: field('Endereço', enderecoController, required: true)),
              SizedBox(width: isMobile ? double.infinity : 250, child: field('Bairro', bairroController, required: true)),
              SizedBox(width: isMobile ? double.infinity : 180, child: field('CEP', cepController)),
              SizedBox(width: isMobile ? double.infinity : 180, child: field('ID Cidade', cidadeController, required: true)),
              SizedBox(width: isMobile ? double.infinity : 180, child: field('Latitude', latitudeController)),
              SizedBox(width: isMobile ? double.infinity : 180, child: field('Longitude', longitudeController)),
              SizedBox(width: isMobile ? double.infinity : 250, child: field('Telefones', telefonesController, required: true)),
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