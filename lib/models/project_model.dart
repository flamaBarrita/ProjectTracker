class Project {
  final String id;
  final String name;
  final String description;
  final int progress;
  final String? imageUrl;

  Project({
    required this.id,
    required this.name,
    required this.description,
    required this.progress,
    this.imageUrl,
  });

  // Este método convierte el JSON de la API en un objeto de Flutter
  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      // int.parse nos asegura que si MockAPI manda el número como texto, no truene la app
      progress: int.parse(json['progress'].toString()),
      imageUrl: json['imageUrl'],
    );
  }
}
