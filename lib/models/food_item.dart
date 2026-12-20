
class FoodItem {
  final String id;
  final String name;
  final String outlet;
  final String outletId;
  final double price;
  final String description;
  final bool isAvailable;
  final int orderCount;

  const FoodItem({
    required this.id,
    required this.name,
    required this.outlet,
    this.outletId = '',
    required this.price,
    required this.description,
    this.isAvailable = true,
    this.orderCount = 0,
  });

  factory FoodItem.fromFirestore({
    required String id,
    required String outletId,
    required String outletName,
    required Map<String, dynamic> data,
  }) {
    return FoodItem(
      id: id,
      name: (data['name'] ?? '') as String,
      outlet: outletName,
      outletId: outletId,
      price: ((data['price'] ?? 0) as num).toDouble(),
      description: (data['description'] ?? '') as String,
      isAvailable: (data['isAvailable'] ?? true) as bool,
      orderCount: ((data['orderCount'] ?? 0) as num).toInt(),
    );
  }
}
