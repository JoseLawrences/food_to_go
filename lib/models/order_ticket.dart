import 'package:cloud_firestore/cloud_firestore.dart';

class TicketItem {
  final String foodId;
  final String name;
  final String outlet;
  final double price;
  final int quantity;

  const TicketItem({
    required this.foodId,
    required this.name,
    required this.outlet,
    required this.price,
    required this.quantity,
  });

  double get subtotal => price * quantity;

  Map<String, dynamic> toMap() => {
        'foodId': foodId,
        'name': name,
        'outlet': outlet,
        'price': price,
        'quantity': quantity,
      };

  factory TicketItem.fromMap(Map<String, dynamic> m) => TicketItem(
        foodId: '${m['foodId'] ?? ''}',
        name: (m['name'] ?? '') as String,
        outlet: (m['outlet'] ?? '') as String,
        price: ((m['price'] ?? 0) as num).toDouble(),
        quantity: ((m['quantity'] ?? 1) as num).toInt(),
      );
}

class OrderTicket {
  final String ticketId;
  final String userId;
  final DateTime dateCreated;
  final List<TicketItem> items;
  final double total;
  String status;
  bool isArchived;

  OrderTicket({
    required this.ticketId,
    this.userId = '',
    required this.dateCreated,
    required this.items,
    required this.total,
    this.status = 'Pending',
    this.isArchived = false,
  });

  Map<String, dynamic> toMap() => {
        'ticketId': ticketId,
        'userId': userId,
        'dateCreated': Timestamp.fromDate(dateCreated),
        'items': items.map((i) => i.toMap()).toList(),
        'total': total,
        'status': status,
        'isArchived': isArchived,
      };

  factory OrderTicket.fromMap(Map<String, dynamic> m) {
    final created = m['dateCreated'];

    return OrderTicket(
      ticketId: (m['ticketId'] ?? '') as String,
      userId: (m['userId'] ?? '') as String,
      dateCreated: created is Timestamp ? created.toDate() : DateTime.now(),
      items: ((m['items'] ?? []) as List)
          .map((e) => TicketItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      total: ((m['total'] ?? 0) as num).toDouble(),
      status: (m['status'] ?? 'Pending') as String,
      isArchived: (m['isArchived'] ?? false) as bool,
    );
  }
}