/*
  Esse model representa uma opção de select.
  Exemplo:
  - estabelecimento
  - local de trabalho
  - setor
*/
class TfdOptionModel {
  final dynamic value;
  final String label;

  TfdOptionModel({
    required this.value,
    required this.label,
  });

  factory TfdOptionModel.fromJson(Map<String, dynamic> json) {
    return TfdOptionModel(
      value: json['value'],
      label: json['label'] ?? '',
    );
  }
}