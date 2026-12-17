class Product {
  const Product({required this.id, required this.title, required this.price});
  final int id;
  final String title;
  final double price;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as int,
    title: json['title'] as String,
    price: (json['price'] as num).toDouble(),
  );
}
