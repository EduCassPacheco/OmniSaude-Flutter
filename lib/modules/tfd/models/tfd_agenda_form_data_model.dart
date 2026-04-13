import 'tfd_simple_option_model.dart';

class TfdAgendaFormDataModel {
  final List<TfdSimpleOptionModel> fila;
  final List<TfdSimpleOptionModel> veiculos;
  final List<TfdSimpleOptionModel> motoristas;
  final List<TfdSimpleOptionModel> destinos;
  final List<TfdSimpleOptionModel> cidades;
  final List<TfdSimpleOptionModel> tipoVagaOptions;
  final List<TfdSimpleOptionModel> motivoViagemOptions;
  final List<TfdSimpleOptionModel> situacaoOptions;
  final bool requiresCidadeOrigem;
  final bool requiresCidadeDestino;

  const TfdAgendaFormDataModel({
    required this.fila,
    required this.veiculos,
    required this.motoristas,
    required this.destinos,
    required this.cidades,
    required this.tipoVagaOptions,
    required this.motivoViagemOptions,
    required this.situacaoOptions,
    required this.requiresCidadeOrigem,
    required this.requiresCidadeDestino,
  });

  static List<TfdSimpleOptionModel> _parseOptions(dynamic data) {
    return (data as List? ?? const [])
        .whereType<Map>()
        .map(
          (item) => TfdSimpleOptionModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  factory TfdAgendaFormDataModel.fromJson(Map<String, dynamic> json) {
    final schema = Map<String, dynamic>.from(json['schema'] ?? {});

    return TfdAgendaFormDataModel(
      fila: _parseOptions(json['fila']),
      veiculos: _parseOptions(json['veiculos']),
      motoristas: _parseOptions(json['motoristas']),
      destinos: _parseOptions(json['destinos']),
      cidades: _parseOptions(json['cidades']),
      tipoVagaOptions: _parseOptions(json['tipoVagaOptions']),
      motivoViagemOptions: _parseOptions(json['motivoViagemOptions']),
      situacaoOptions: _parseOptions(json['situacaoOptions']),
      requiresCidadeOrigem: schema['requiresCidadeOrigem'] == true,
      requiresCidadeDestino: schema['requiresCidadeDestino'] == true,
    );
  }
}
