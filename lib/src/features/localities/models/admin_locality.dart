class AdminLocality {
  const AdminLocality({
    required this.id,
    required this.name,
    required this.slug,
  });
  final String id;
  final String name;
  final String slug;
  factory AdminLocality.fromJson(Map<String, Object?> json) => AdminLocality(
    id: json['id']! as String,
    name: json['name']! as String,
    slug: json['slug']! as String,
  );
}
