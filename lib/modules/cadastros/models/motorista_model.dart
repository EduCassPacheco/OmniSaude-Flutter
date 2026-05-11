class MotoristaModel {
  final int? id;
  final String cnhRegistro;
  final String cnhValidade;
  final String cnhPrimeiraHabilitacao;
  final String cnhCategoria;
  final String cnhEmissao;
  final int idCadSexo;
  final int? idCadCidadao;

  MotoristaModel({
    this.id,
    required this.cnhRegistro,
    required this.cnhValidade,
    required this.cnhPrimeiraHabilitacao,
    required this.cnhCategoria,
    required this.cnhEmissao,
    required this.idCadSexo,
    this.idCadCidadao,
  });

 factory MotoristaModel.fromJson(Map<String, dynamic> json) {
  return MotoristaModel(
    id: json['id'] == null
        ? null
        : int.tryParse(json['id'].toString()),

    cnhRegistro: (json['cnh_registro'] ?? '').toString(),
    cnhValidade: (json['cnh_validade'] ?? '').toString(),
    cnhPrimeiraHabilitacao:
        (json['cnh_primeira_habilitacao'] ?? '').toString(),
    cnhCategoria: (json['cnh_categoria'] ?? '').toString(),
    cnhEmissao: (json['cnh_emissao'] ?? '').toString(),

    idCadSexo: int.tryParse(json['id_cad_sexo'].toString()) ?? 0,

    idCadCidadao: json['id_cad_cidadao'] == null
        ? null
        : int.tryParse(json['id_cad_cidadao'].toString()),
  );
}

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cnh_registro': cnhRegistro,
      'cnh_validade': cnhValidade,
      'cnh_primeira_habilitacao': cnhPrimeiraHabilitacao,
      'cnh_categoria': cnhCategoria,
      'cnh_emissao': cnhEmissao,
      'id_cad_sexo': idCadSexo,
      'id_cad_cidadao': idCadCidadao,
    };
  }
}