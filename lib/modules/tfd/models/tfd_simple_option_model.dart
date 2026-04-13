class TfdSimpleOptionModel {
  final dynamic value;
  final String label;

  TfdSimpleOptionModel({
    required this.value,
    required this.label,
  });

  factory TfdSimpleOptionModel.fromJson(Map<String, dynamic> json) {
    return TfdSimpleOptionModel(
      value: json['value'],
      label: json['label'] ?? '',
    );
  }
}