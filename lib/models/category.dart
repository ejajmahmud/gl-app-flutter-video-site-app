class Category {
  final String id;
  final String name;
  final String slug;
  final String? icon;
  final String? description;
  final int count;
  final List<Category> children;

  Category({
    required this.id,
    required this.name,
    this.slug = '',
    this.icon,
    this.description,
    this.count = 0,
    this.children = const [],
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id']?.toString() ?? '',
    name: json['name'] ?? '',
    slug: json['slug'] ?? '',
    icon: json['icon'],
    description: json['description'],
    count: json['video_count'] ?? json['count'] ?? 0,
    children: json['children'] is List
        ? (json['children'] as List).map((e) => Category.fromJson(e)).toList()
        : [],
  );
}
