class DestinoModel {
  final int? id;
  final String cnes;
  final String descricao;
  final String endereco;
  final String bairro;
  final String? cep;
  final String idCadCidade;
  final String? latitude;
  final String? longitude;
  final String telefones;

  DestinoModel({
    this.id,
    required this.cnes,
    required this.descricao,
    required this.endereco,
    required this.bairro,
    this.cep,
    required this.idCadCidade,
    this.latitude,
    this.longitude,
    required this.telefones,
  });

  factory DestinoModel.fromJson(Map<String, dynamic> json) {
    return DestinoModel(
      id: json['id'],
      cnes: (json['cnes'] ?? '').toString(),
      descricao: (json['descricao'] ?? '').toString(),
      endereco: (json['endereco'] ?? '').toString(),
      bairro: (json['bairro'] ?? '').toString(),
      cep: json['cep']?.toString(),
      idCadCidade: (json['id_cad_cidade'] ?? '').toString(),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      telefones: (json['telefones'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cnes': cnes,
      'descricao': descricao,
      'endereco': endereco,
      'bairro': bairro,
      'cep': cep,
      'id_cad_cidade': idCadCidade,
      'latitude': latitude,
      'longitude': longitude,
      'telefones': telefones,
    };
  }
}