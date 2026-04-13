class ModuloModel {
  final int id;
  final String nome;
  final String path;
  final String slug;

  ModuloModel({
    required this.id,
    required this.nome,
    required this.path,
    required this.slug,
  });

  factory ModuloModel.fromJson(Map<String, dynamic> json) {
    return ModuloModel(
      id: json['id'],
      nome: json['nome'] ?? '',
      path: json['path'] ?? '',
      slug: json['slug'] ?? '',
    );
  }
}