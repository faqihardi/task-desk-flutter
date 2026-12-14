class CategoryModel {
  final String id, name, iconName;
  final bool isActive;
  CategoryModel({
    required this.id,
    required this.name,
    required this.iconName,
    required this.isActive,
  });
  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
    id: j['id'],
    name: j['name'],
    iconName: j['icon_name'] ?? 'category',
    isActive: j['is_active'] ?? true,
  );
}
