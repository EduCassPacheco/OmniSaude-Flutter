class VeiculoModel {
  final int? id;
  final String modelo;
  final String marca;
  final String? placa;
  final String ano;
  final String? chassi;
  final double? quilometragemAnterior;
  final String? dataTrocaOleo;
  final int? kmRodadosTrocaOleo;
  final String? tipoVeiculo;
  final int quantidadeVaga;
  final String? codigoCarro;
  final bool status;

  VeiculoModel({
    this.id,
    required this.modelo,
    required this.marca,
    this.placa,
    required this.ano,
    this.chassi,
    this.quilometragemAnterior,
    this.dataTrocaOleo,
    this.kmRodadosTrocaOleo,
    this.tipoVeiculo,
    required this.quantidadeVaga,
    this.codigoCarro,
    required this.status,
  });

 factory VeiculoModel.fromJson(Map<String, dynamic> json) {
  return VeiculoModel(
    id: json['id'] == null ? null : int.tryParse(json['id'].toString()),
    modelo: (json['modelo'] ?? '').toString(),
    marca: (json['marca'] ?? '').toString(),
    placa: json['placa']?.toString(),
    ano: (json['ano'] ?? '').toString(),
    chassi: json['chassi']?.toString(),
    quilometragemAnterior: json['quilometragem_anterior'] == null
        ? null
        : double.tryParse(json['quilometragem_anterior'].toString()),
    dataTrocaOleo: json['data_troca_oleo']?.toString(),
    kmRodadosTrocaOleo: json['km_rodados_troca_oleo'] == null
        ? null
        : int.tryParse(json['km_rodados_troca_oleo'].toString()),
   tipoVeiculo: json['tipo_veiculo']?.toString(),
    quantidadeVaga: int.tryParse(json['quantidade_vaga'].toString()) ?? 0,
    codigoCarro: json['codigo_carro']?.toString(),
    status: json['status'] == true || json['status'].toString() == 'true',
  );
}

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'modelo': modelo,
      'marca': marca,
      'placa': placa,
      'ano': ano,
      'chassi': chassi,
      'quilometragem_anterior': quilometragemAnterior,
      'data_troca_oleo': dataTrocaOleo,
      'km_rodados_troca_oleo': kmRodadosTrocaOleo,
      'tipo_veiculo': tipoVeiculo,
      'quantidade_vaga': quantidadeVaga,
      'codigo_carro': codigoCarro,
      'status': status,
    };
  }
}