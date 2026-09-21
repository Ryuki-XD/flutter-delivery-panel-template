import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/delivery_order.dart';
import '../services/order_service.dart';

/// Holds the signed-in partner and their live order list.
///
/// The Firestore subscription is opened when a user signs in and cancelled on
/// sign-out, so a signed-out app holds no listeners and no order data.
class AppState extends ChangeNotifier {
  AppState({FirebaseAuth? auth, OrderService? orders})
      : _auth = auth ?? FirebaseAuth.instance,
        _orders = orders ?? OrderService() {
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  final FirebaseAuth _auth;
  final OrderService _orders;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<List<DeliveryOrder>>? _orderSub;

  User? get user => _auth.currentUser;
  bool get isSignedIn => user != null;

  List<DeliveryOrder> _all = const [];
  bool _loading = false;
  String? _error;

  bool get isLoading => _loading;
  String? get error => _error;

  List<DeliveryOrder> get pending =>
      _all.where((o) => !o.isComplete).toList(growable: false);
  List<DeliveryOrder> get delivered =>
      _all.where((o) => o.isComplete).toList(growable: false);

  int get pendingCount => pending.length;
  int get deliveredCount => delivered.length;
  int get totalCount => _all.length;

  void _onAuthChanged(User? user) {
    _orderSub?.cancel();
    _orderSub = null;
    _all = const [];
    _error = null;
    _loading = user != null;

    if (user == null) {
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();

    _orderSub = _orders.watchAssigned(user.uid).listen(
      (orders) {
        _all = orders;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _error = e.toString();
        _loading = false;
        notifyListeners();
      },
    );
  }

  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      // Deliberately vague: telling callers which half was wrong helps
      // attackers enumerate valid accounts.
      return switch (e.code) {
        'invalid-email' => 'That email address is not valid.',
        'too-many-requests' => 'Too many attempts. Try again shortly.',
        'network-request-failed' => 'No connection. Check your network.',
        _ => 'Wrong email or password.',
      };
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> advance(DeliveryOrder order) => _orders.advance(order);

  @override
  void dispose() {
    _authSub?.cancel();
    _orderSub?.cancel();
    super.dispose();
  }
}
