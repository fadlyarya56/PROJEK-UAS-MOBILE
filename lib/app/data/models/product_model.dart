class ProductModel {
  final int? id;
  final String name;
  final String category;
  final int price;
  final int stock;
  final String? description;
  final String? imageUrl;

  ProductModel({
    this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    this.description,
    this.imageUrl,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String? ?? 'Umum',
      price: map['price'] as int,
      stock: map['stock'] as int,
      description: map['description'] as String?,
      imageUrl: map['image_url'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'stock': stock,
      'description': description,
      'image_url': imageUrl,
    };
  }
}