import 'package:cloud_firestore/cloud_firestore.dart';

/// The stages an order moves through, in order.
enum DeliveryStatus { confirmed, outForDelivery, delivered }

extension DeliveryStatusX on DeliveryStatus {
  /// Value stored in Firestore. Kept stable — changing these breaks old data.
  String get wireName => switch (this) {
        DeliveryStatus.confirmed => 'confirmed',
        DeliveryStatus.outForDelivery => 'out_for_delivery',
        DeliveryStatus.delivered => 'delivered',
      };

  /// The next stage, or null if the order is already complete.
  DeliveryStatus? get next => switch (this) {
        DeliveryStatus.confirmed => DeliveryStatus.outForDelivery,
        DeliveryStatus.outForDelivery => DeliveryStatus.delivered,
        DeliveryStatus.delivered => null,
      };

  static DeliveryStatus fromWire(String? value) => switch (value) {
        'out_for_delivery' => DeliveryStatus.outForDelivery,
        'delivered' => DeliveryStatus.delivered,
        _ => DeliveryStatus.confirmed,
      };
}

/// A single line on an order.
class OrderItem {
  const OrderItem({required this.name, required this.quantity, required this.price});

  final String name;
  final int quantity;
  final double price;

  double get lineTotal => quantity * price;

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
        name: (map['name'] ?? '') as String,
        quantity: (map['quantity'] as num?)?.toInt() ?? 0,
        price: (map['price'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'quantity': quantity,
        'price': price,
      };
}

/// An order assigned to a delivery partner.
class DeliveryOrder {
  const DeliveryOrder({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.items,
    required this.total,
    required this.status,
    required this.assignedTo,
    this.createdAt,
    this.codAmount = 0,
  });

  final String id;
  final String customerName;
  final String phone;
  final String address;
  final List<OrderItem> items;
  final double total;
  final DeliveryStatus status;

  /// UID of the delivery partner this order belongs to.
  final String assignedTo;
  final DateTime? createdAt;

  /// Cash to collect on delivery. Zero for prepaid orders.
  final double codAmount;

  bool get isComplete => status == DeliveryStatus.delivered;
  bool get isCashOnDelivery => codAmount > 0;

  factory DeliveryOrder.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return DeliveryOrder(
      id: doc.id,
      customerName: (data['customerName'] ?? '') as String,
      phone: (data['phone'] ?? '') as String,
      address: (data['address'] ?? '') as String,
      items: ((data['items'] as List<dynamic>?) ?? const [])
          .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      total: (data['total'] as num?)?.toDouble() ?? 0,
      status: DeliveryStatusX.fromWire(data['status'] as String?),
      assignedTo: (data['assignedTo'] ?? '') as String,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      codAmount: (data['codAmount'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'customerName': customerName,
        'phone': phone,
        'address': address,
        'items': items.map((i) => i.toMap()).toList(),
        'total': total,
        'status': status.wireName,
        'assignedTo': assignedTo,
        'codAmount': codAmount,
        'createdAt': createdAt == null ? null : Timestamp.fromDate(createdAt!),
      };
}
