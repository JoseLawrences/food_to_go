import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/food_item.dart';
import '../models/order_ticket.dart';
import '../models/user_profile.dart';
import '../services/app_theme_controller.dart';

typedef _Doc = QueryDocumentSnapshot<Map<String, dynamic>>;

class FoodToGoViewModel extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  late SharedPreferences _prefs;

  String _uid = '';

  // Set by AuthGate before initialize().
  UserProfile? profile;
  bool get isStaff => profile?.isStaff ?? false;

  bool isInitialized = false;
  bool isDarkMode = false;

  // LIVE MENU DATA (filled from Firestore)

  List<String> outlets = [];
  List<FoodItem> foods = [];

  List<_Doc> _outletDocs = [];
  List<_Doc> _menuDocs = [];

  // CART

  // Source of truth, mirrored in users/{uid}/cart.
  final Map<String, int> _cartQty = {};

  // Built from _cartQty + foods.
  final Map<String, CartItem> _cart = {};

  // Temporary cart used before committing to the main cart.
  final Map<String, CartItem> _draftCart = {};

  final Set<String> _favorites = {};

  final List<OrderTicket> _tickets = [];

  StreamSubscription? _outletsSub;
  StreamSubscription? _menuSub;
  StreamSubscription? _cartSub;
  StreamSubscription? _ordersSub;

  static const List<String> ticketStatuses = [
    'Pending',
    'Preparing',
    'Ready',
    'Completed',
  ];

  // GETTERS

  List<CartItem> get cartItems => _cart.values.toList();

  List<CartItem> get draftCartItems => _draftCart.values.toList();

  CartItem? get draftCartItem {
    if (_draftCart.isEmpty) return null;
    return _draftCart.values.first;
  }

  List<OrderTicket> get tickets => activeTickets;

  List<OrderTicket> get activeTickets => List.unmodifiable(
        _tickets.where((ticket) => !ticket.isArchived),
      );

  List<OrderTicket> get archivedTickets => List.unmodifiable(
        _tickets.where((ticket) => ticket.isArchived),
      );

  List<FoodItem> get favoriteFoods =>
      foods.where((food) => _favorites.contains(food.id)).toList();

  bool isFavorite(String foodId) => _favorites.contains(foodId);

  int get cartCount => _cart.values.fold(
        0,
        (sum, item) => sum + item.quantity,
      );

  double get totalPrice => _cart.values.fold(
        0.0,
        (sum, item) => sum + item.subtotal,
      );

  double get draftTotal => _draftCart.values.fold(
        0.0,
        (sum, item) => sum + item.subtotal,
      );

  bool get hasUnavailableItems =>
      _cart.values.any((item) => !item.food.isAvailable);

  List<FoodItem> foodsForOutlet(String outlet) {
    return foods.where((food) => food.outlet == outlet).toList();
  }

  FoodItem? foodById(String id) {
    for (final food in foods) {
      if (food.id == id) return food;
    }
    return null;
  }

  // INITIALIZATION

  Future<void> initialize(String uid) async {
    _uid = uid;
    _prefs = await SharedPreferences.getInstance();

    _loadFavorites();
    isDarkMode = _prefs.getBool('darkMode') ?? false;

    _listenMenu();
    _listenCart();
    _listenOrders();

    isInitialized = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _outletsSub?.cancel();
    _menuSub?.cancel();
    _cartSub?.cancel();
    _ordersSub?.cancel();
    super.dispose();
  }

  void _logError(Object e) => debugPrint('Firestore error: $e');

  // MENU SYNC

  void _listenMenu() {
    _outletsSub = _db.collection('outlets').snapshots().listen((snap) {
      _outletDocs = snap.docs;
      _rebuildMenu();
    }, onError: _logError);

    _menuSub = _db.collectionGroup('menu').snapshots().listen((snap) {
      _menuDocs = snap.docs;
      _rebuildMenu();
    }, onError: _logError);
  }

  void _rebuildMenu() {
    // outletId -> name, for active outlets only
    final names = <String, String>{};

    for (final doc in _outletDocs) {
      final data = doc.data();
      final active = (data['isActive'] ?? true) as bool;
      if (!active) continue;
      names[doc.id] = (data['name'] ?? '') as String;
    }

    outlets = names.values.toSet().toList()..sort();

    final list = <FoodItem>[];

    for (final doc in _menuDocs) {
      final outletId = doc.reference.parent.parent?.id;
      final outletName = names[outletId];
      if (outletId == null || outletName == null) continue;

      list.add(
        FoodItem.fromFirestore(
          id: doc.id,
          outletId: outletId,
          outletName: outletName,
          data: doc.data(),
        ),
      );
    }

    list.sort((a, b) => a.name.compareTo(b.name));
    foods = list;

    _rebuildCart();
  }

  // CART SYNC

  CollectionReference<Map<String, dynamic>> get _cartCol =>
      _db.collection('users').doc(_uid).collection('cart');

  void _listenCart() {
    _cartSub = _cartCol.snapshots().listen((snap) {
      _cartQty.clear();
      for (final doc in snap.docs) {
        final qty = ((doc.data()['quantity'] ?? 0) as num).toInt();
        if (qty > 0) _cartQty[doc.id] = qty;
      }
      _rebuildCart();
    }, onError: _logError);
  }

  void _rebuildCart() {
    _cart.clear();

    _cartQty.forEach((foodId, qty) {
      final food = foodById(foodId);
      if (food != null) {
        _cart[foodId] = CartItem(food: food, quantity: qty);
      }
    });

    notifyListeners();
  }

  // Updates the screen immediately, then writes to Firestore
  // without waiting, so the app still works while offline.
  void _setQuantity(String foodId, int quantity) {
    if (quantity <= 0) {
      _cartQty.remove(foodId);
      _cartCol.doc(foodId).delete().catchError(_logError);
    } else {
      _cartQty[foodId] = quantity;
      _cartCol
          .doc(foodId)
          .set({'foodId': foodId, 'quantity': quantity})
          .catchError(_logError);
    }
    _rebuildCart();
  }

  // ORDER SYNC

  void _listenOrders() {
    // Customers see their own orders. Staff see all orders.
    final Query<Map<String, dynamic>> query = isStaff
        ? _db.collection('orders')
        : _db.collection('orders').where('userId', isEqualTo: _uid);

    _ordersSub = query.snapshots().listen((snap) {
      final list =
          snap.docs.map((d) => OrderTicket.fromMap(d.data())).toList();

      list.sort((a, b) => b.dateCreated.compareTo(a.dateCreated));

      _tickets
        ..clear()
        ..addAll(list);

      notifyListeners();
    }, onError: _logError);
  }

  // FAVORITES (saved on this device, separate for each user)

  String get _favoritesKey => 'favorites_$_uid';

  void _loadFavorites() {
    final data = _prefs.getString(_favoritesKey);

    if (data == null) return;

    try {
      final List decoded = jsonDecode(data);
      _favorites.addAll(decoded.map((id) => id.toString()));
    } catch (_) {
      _favorites.clear();
    }
  }

  Future<void> toggleFavorite(FoodItem food) async {
    if (_favorites.contains(food.id)) {
      _favorites.remove(food.id);
    } else {
      _favorites.add(food.id);
    }

    notifyListeners();

    await _prefs.setString(
      _favoritesKey,
      jsonEncode(_favorites.toList()),
    );
  }

  // TEMPORARY CART

  Future<void> startDraft(FoodItem food) async {
    _draftCart.clear();

    final existingItem = _cart[food.id];

    _draftCart[food.id] = CartItem(
      food: food,
      quantity: existingItem?.quantity ?? 1,
    );

    notifyListeners();
  }

  void increaseDraftQuantity() {
    final item = draftCartItem;
    if (item == null) return;

    item.quantity++;
    notifyListeners();
  }

  void decreaseDraftQuantity() {
    final item = draftCartItem;
    if (item == null) return;

    if (item.quantity > 1) {
      item.quantity--;
    }

    notifyListeners();
  }

  void discardDraft() {
    _draftCart.clear();
    notifyListeners();
  }

  Future<void> commitDraftToCart() async {
    final item = draftCartItem;
    if (item == null) return;

    _draftCart.clear();
    _setQuantity(item.food.id, item.quantity);
  }

  // MAIN CART

  Future<void> addToCart(FoodItem food) async {
    if (!food.isAvailable) return;
    _setQuantity(food.id, (_cartQty[food.id] ?? 0) + 1);
  }

  Future<void> increaseQuantity(String foodId) async {
    final qty = _cartQty[foodId];
    if (qty == null) return;
    _setQuantity(foodId, qty + 1);
  }

  Future<void> decreaseQuantity(String foodId) async {
    final qty = _cartQty[foodId];
    if (qty == null) return;
    _setQuantity(foodId, qty - 1);
  }

  Future<void> removeFromCart(String foodId) async {
    _setQuantity(foodId, 0);
  }

  // THEME

  Future<void> toggleDarkMode(bool value) async {
    isDarkMode = value;

    await AppThemeController.setDarkMode(value);

    notifyListeners();
  }

  // ORDER GENERATION

  Future<OrderTicket?> placeOrder() async {
    if (_cart.isEmpty || hasUnavailableItems) return null;

    final now = DateTime.now();

    final ticket = OrderTicket(
      ticketId: 'FTG-${now.millisecondsSinceEpoch}',
      userId: _uid,
      dateCreated: now,
      items: _cart.values.map((item) {
        return TicketItem(
          foodId: item.food.id,
          name: item.food.name,
          outlet: item.food.outlet,
          price: item.food.price,
          quantity: item.quantity,
        );
      }).toList(),
      total: totalPrice,
    );

    // Save the order and clear the cart in one batch.
    final batch = _db.batch();
    batch.set(_db.collection('orders').doc(ticket.ticketId), ticket.toMap());
    for (final foodId in _cartQty.keys) {
      batch.delete(_cartCol.doc(foodId));
    }
    batch.commit().catchError(_logError);

    _tickets.insert(0, ticket);
    _cartQty.clear();
    _rebuildCart();

    return ticket;
  }

  // TICKETS

  OrderTicket? _findTicket(String ticketId) {
    for (final ticket in _tickets) {
      if (ticket.ticketId == ticketId) return ticket;
    }
    return null;
  }

  DocumentReference<Map<String, dynamic>> _orderDoc(String ticketId) =>
      _db.collection('orders').doc(ticketId);

  Future<void> cycleTicketStatus(String ticketId) async {
    final ticket = _findTicket(ticketId);
    if (ticket == null || ticket.isArchived) return;

    final currentIndex = ticketStatuses.indexOf(ticket.status);
    final nextIndex = currentIndex == -1
        ? 0
        : (currentIndex + 1) % ticketStatuses.length;

    await updateTicketStatus(ticketId, ticketStatuses[nextIndex]);
  }

  Future<void> updateTicketStatus(
    String ticketId,
    String newStatus,
  ) async {
    final ticket = _findTicket(ticketId);
    if (ticket == null || ticket.isArchived) return;
    if (!ticketStatuses.contains(newStatus)) return;

    ticket.status = newStatus;
    notifyListeners();

    _orderDoc(ticketId).update({'status': newStatus}).catchError(_logError);
  }

  // SOFT DELETE: hidden from Active Tickets.
  Future<void> archiveTicket(String ticketId) async {
    final ticket = _findTicket(ticketId);
    if (ticket == null) return;

    ticket.isArchived = true;
    notifyListeners();

    _orderDoc(ticketId).update({'isArchived': true}).catchError(_logError);
  }

  Future<void> restoreTicket(String ticketId) async {
    final ticket = _findTicket(ticketId);
    if (ticket == null) return;

    ticket.isArchived = false;
    notifyListeners();

    _orderDoc(ticketId).update({'isArchived': false}).catchError(_logError);
  }

  // HARD DELETE
  Future<void> deleteTicket(String ticketId) async {
    _tickets.removeWhere((ticket) => ticket.ticketId == ticketId);
    notifyListeners();

    _orderDoc(ticketId).delete().catchError(_logError);
  }
}