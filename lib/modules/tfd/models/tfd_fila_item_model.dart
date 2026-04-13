class TfdFilaItemModel {
  final int id;
  final String? nome;
  final String? cpf;
  final String? cns;
  final String? telefoneContato;
  final String? dataEntrada;
  final String? dataSaida;
  final int? status;
  final int? autorizacao;

  TfdFilaItemModel({
    required this.id,
    this.nome,
    this.cpf,
    this.cns,
    this.telefoneContato,
    this.dataEntrada,
    this.dataSaida,
    this.status,
    this.autorizacao,
  });

  // Converte qualquer valor numérico vindo do JSON para int
  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  factory TfdFilaItemModel.fromJson(Map<String, dynamic> json) {
    return TfdFilaItemModel(
      id: _toInt(json['id']) ?? 0,
      nome: json['nome']?.toString(),
      cpf: json['cpf']?.toString(),
      cns: json['cns']?.toString(),
      telefoneContato: json['telefone_contato']?.toString(),
      dataEntrada: json['data_entrada']?.toString(),
      dataSaida: json['data_saida']?.toString(),
      status: _toInt(json['status']),
      autorizacao: _toInt(json['autorizacao']),
    );
  }
}