class Category {
final int categoryId;
final String name;
final String? slug;
final String? imageUrl;
final bool isActive;


Category({
required this.categoryId,
required this.name,
this.slug,
this.imageUrl,
required this.isActive,
});


factory Category.fromJson(Map<String, dynamic> json) {
return Category(
categoryId: json['category_id'] is int
? json['category_id'] as int
: int.tryParse('${json['category_id']}') ?? 0,
name: json['name'] ?? '',
slug: json['slug'] as String?,
imageUrl: json['image_url'] as String?,
isActive: (json['is_active'] == 1 || json['is_active'] == '1'),
);
}


Map<String, dynamic> toJson() => {
'category_id': categoryId,
'name': name,
'slug': slug,
'image_url': imageUrl,
'is_active': isActive ? 1 : 0,
};
}