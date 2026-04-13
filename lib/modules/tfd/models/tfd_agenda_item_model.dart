class TfdAgendaItemModel {
  final int id;
  final int? idTfdFila;
  final String? pacienteNome;
  final String? pacienteCpf;
  final String? pacienteCns;
  final String? veiculoDescricao;
  final String? motoristaNome;
  final String? destinoDescricao;
  final String? destinoCidade;
  final String? dataSaida;
  final String? horaSaida;
  final String? dataRetorno;
  final String? horaRetorno;
  final int? situacao;
  final String? situacaoDescricao;
  final bool statusAgenda;
  final bool acompanhante;
  final String? acompanhanteNome;

  const TfdAgendaItemModel({
    required this.id,
    this.idTfdFila,
    this.pacienteNome,
    this.pacienteCpf,
    this.pacienteCns,
    this.veiculoDescricao,
    this.motoristaNome,
    this.destinoDescricao,
    this.destinoCidade,
    this.dataSaida,
    this.horaSaida,
    this.dataRetorno,
    this.horaRetorno,
    this.situacao,
    this.situacaoDescricao,
    required this.statusAgenda,
    required this.acompanhante,
    this.acompanhanteNome,
  });

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value == 1 || value == '1' || value == 'true') return true;
    return false;
  }

  factory TfdAgendaItemModel.fromJson(Map<String, dynamic> json) {
    final paciente = Map<String, dynamic>.from(json['paciente'] ?? {});
    final veiculo = Map<String, dynamic>.from(json['veiculo'] ?? {});
    final motorista = Map<String, dynamic>.from(json['motorista'] ?? {});
    final destino = Map<String, dynamic>.from(json['destino'] ?? {});

    return TfdAgendaItemModel(
      id: _toInt(json['id']) ?? 0,
      idTfdFila: _toInt(json['id_tfd_fila']),
      pacienteNome: paciente['nome']?.toString(),
      pacienteCpf: paciente['cpf']?.toString(),
      pacienteCns: paciente['cns']?.toString(),
      veiculoDescricao: veiculo['descricao']?.toString(),
      motoristaNome: motorista['nome']?.toString(),
      destinoDescricao: destino['descricao']?.toString(),
      destinoCidade: destino['cidade']?.toString(),
      dataSaida: json['data_saida']?.toString(),
      horaSaida: json['hora_saida']?.toString(),
      dataRetorno: json['data_retorno']?.toString(),
      horaRetorno: json['hora_retorno']?.toString(),
      situacao: _toInt(json['situacao']),
      situacaoDescricao: json['situacao_descricao']?.toString(),
      statusAgenda: json['status_agenda'] != false,
      acompanhante: _toBool(json['acompanhante']),
      acompanhanteNome: json['acompanhante_nome']?.toString(),
    );
  }
}
