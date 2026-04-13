/*
  Esse model representa um botão do menu do TFD.
*/
class TfdMenuItemModel {
  final String codigo;
  final String titulo;
  final String slug;
  final String icon;
  final bool enabled;

  TfdMenuItemModel({
    required this.codigo,
    required this.titulo,
    required this.slug,
    required this.icon,
    required this.enabled,
  });

  factory TfdMenuItemModel.fromJson(Map<String, dynamic> json) {
    return TfdMenuItemModel(
      codigo: json['codigo'] ?? '',
      titulo: json['titulo'] ?? '',
      slug: json['slug'] ?? '',
      icon: json['icon'] ?? '',
      enabled: json['enabled'] ?? false,
    );
  }
}