class Product {
  final int id;
  final String name;
  final String category;
  final double price;
  final String description;
  final String imageUrl;

  const Product({required this.id, required this.name, required this.category,
    required this.price, required this.description, required this.imageUrl});

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: (json['id'] as num).toInt(),
    name: (json['title'] ?? 'Produk Kue').toString(),
    category: (json['category'] ?? 'Kue').toString(),
    price: (json['price'] as num).toDouble(),
    description: (json['description'] ?? 'Produk Sweetcakes').toString(),
    imageUrl: (json['thumbnail'] ?? '').toString(),
  );

  Map<String, dynamic> toJson() => {'id': id, 'title': name, 'category': category,
    'price': price, 'description': description, 'thumbnail': imageUrl};
}
