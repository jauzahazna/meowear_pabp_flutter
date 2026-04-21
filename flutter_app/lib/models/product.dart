class Product {
  final String id;
  final String name;
  final int price;
  final String image;
  final String description;
  final int stock;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.description,
    this.stock = 0,
    required this.category,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? 'No Name',
      price: json['price'] ?? 0,
      image: json['image'] ?? '',
      description: json['description'] ?? '',
      stock: json['stock'] ?? 0,
      category: json['category'] ?? 'sepatu',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'image': image,
      'description': description,
      'stock': stock,
      'category': category,
    };
  }
}
