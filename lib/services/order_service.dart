import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/delivery_order.dart';

/// Reads and writes orders. Every query is scoped to one delivery partner, so
/// a driver can only ever see their own work — enforce the same rule in your
/// Firestore security rules, since client-side filtering is not security.
class OrderService {
  OrderService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const collection = 'orders';

  CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection(collection);

  /// Live stream of the orders assigned to [uid], newest first.
  Stream<List<DeliveryOrder>> watchAssigned(String uid) => _orders
      .where('assignedTo', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map(DeliveryOrder.fromDoc).toList());

  /// Moves an order to its next stage. Writing the timestamp alongside the
  /// status keeps a simple audit trail without a separate collection.
  Future<void> advance(DeliveryOrder order) async {
    final next = order.status.next;
    if (next == null) return;

    await _orders.doc(order.id).update({
      'status': next.wireName,
      '${next.wireName}At': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setStatus(String orderId, DeliveryStatus status) =>
      _orders.doc(orderId).update({
        'status': status.wireName,
        '${status.wireName}At': FieldValue.serverTimestamp(),
      });
}
