/*
  Esse model representa uma opção de select.
  Exemplo:
  - estabelecimento
  - local de trabalho
  - setor
*/
class EstoqueOptionModel {
  final dynamic value;
  final String label;

  EstoqueOptionModel({
    required this.value,
    required this.label,
  });

  factory EstoqueOptionModel.fromJson(Map<String, dynamic> json) {
    return EstoqueOptionModel(
      value: json['value'],
      label: json['label'] ?? '',
    );
  }
}