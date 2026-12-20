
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

  Map<String, dynamic> toMap() {
    return {
      'foodId': foodId,
      'name': name,
      'outlet': outlet,
      'price': price,
      'quantity': quantity,
    };
  }

  factory TicketItem.fromMap(Map<String, dynamic> map) {
    return TicketItem(
      foodId: '${map['foodId'] ?? ''}',
      name: (map['name'] ?? '') as String,
      outlet: (map['outlet'] ?? '') as String,
      price: ((map['price'] ?? 0) as num).toDouble(),
      quantity: ((map['quantity'] ?? 1) as num).toInt(),
    );
  }
}

class OrderTicket {
  final String ticketId;
  final String userId;
  final DateTime dateCreated;
  final List<TicketItem> items;
  final double total;

  // NEW: Payment method.
  final String paymentMethod;

  String status;
  bool isArchived;

  OrderTicket({
    required this.ticketId,
    this.userId = '',
    required this.dateCreated,
    required this.items,
    required this.total,
    this.paymentMethod = 'Counter Payment',
    this.status = 'Pending',
    this.isArchived = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'ticketId': ticketId,
      'userId': userId,
      'dateCreated': Timestamp.fromDate(dateCreated),
      'items': items.map((item) => item.toMap()).toList(),
      'total': total,
      'paymentMethod': paymentMethod,
      'status': status,
      'isArchived': isArchived,
    };
  }

  factory OrderTicket.fromMap(Map<String, dynamic> map) {
    final created = map['dateCreated'];

    return OrderTicket(
      ticketId: (map['ticketId'] ?? '') as String,
      userId: (map['userId'] ?? '') as String,
      dateCreated: created is Timestamp
          ? created.toDate()
          : DateTime.now(),
      items: ((map['items'] ?? []) as List)
          .map(
            (item) => TicketItem.fromMap(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      total: ((map['total'] ?? 0) as num).toDouble(),

      // Old tickets default to Counter Payment.
      paymentMethod:
          (map['paymentMethod'] ?? 'Counter Payment') as String,

      status: (map['status'] ?? 'Pending') as String,
      isArchived: (map['isArchived'] ?? false) as bool,
    );
  }
}
