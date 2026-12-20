import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/food_item.dart';
import '../models/order_ticket.dart';
import '../models/user_profile.dart';
import '../services/app_theme_controller.dart';
import '../services/user_service.dart';

typedef _Doc = QueryDocumentSnapshot<Map<String, dynamic>>;

class FoodToGoViewModel extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final UserService _userService = UserService();

  late SharedPreferences _prefs;

  String _uid = '';

  // USER PROFILE

  UserProfile? profile;

  bool get isStaff => profile?.isStaff ?? false;

  // APPLICATION STATE

  bool isInitialized = false;
  bool isDarkMode = false;

  // MENU DATA

  List<String> outlets = [];
  List<FoodItem> foods = [];

  List<_Doc> _outletDocs = [];
  List<_Doc> _menuDocs = [];

  // CART DATA

  // Main cart quantities.
  final Map<String, int> _cartQty = {};

  // Main cart items.
  final Map<String, CartItem> _cart = {};

  // Temporary cart.
  final Map<String, CartItem> _draftCart = {};

  // FAVORITES

  final Set<String> _favorites = {};

  // TICKETS

  final List<OrderTicket> _tickets = [];

  // STREAM SUBSCRIPTIONS

  StreamSubscription? _outletsSub;
  StreamSubscription? _menuSub;
  StreamSubscription? _cartSub;
  StreamSubscription? _ordersSub;

  // ORDER STATUSES

  static const List<String> ticketStatuses = [
    'Pending',
    'Preparing',
    'Ready',
    'Completed',
  ];

  // PAYMENT METHODS

  static const String counterPayment = 'Counter Payment';

  static const String onlinePaymentPending =
      'Online Payment (Pending)';

  static const List<String> paymentMethods = [
    counterPayment,
    onlinePaymentPending,
  ];

  // =========================================================
  // GETTERS
  // =========================================================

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

  List<FoodItem> get favoriteFoods {
    return foods
        .where((food) => _favorites.contains(food.id))
        .toList();
  }

  List<FoodItem> get firstThreeFavorites {
    return favoriteFoods.take(3).toList();
  }

  bool isFavorite(String foodId) {
    return _favorites.contains(foodId);
  }

  int get cartCount {
    return _cart.values.fold(
      0,
      (total, item) => total + item.quantity,
    );
  }

  double get totalPrice {
    return _cart.values.fold(
      0.0,
      (total, item) => total + item.subtotal,
    );
  }

  double get draftTotal {
    return _draftCart.values.fold(
      0.0,
      (total, item) => total + item.subtotal,
    );
  }

  bool get hasUnavailableItems {
    return _cart.values.any(
      (item) => !item.food.isAvailable,
    );
  }

  List<FoodItem> foodsForOutlet(String outlet) {
    return foods
        .where((food) => food.outlet == outlet)
        .toList();
  }

  FoodItem? foodById(String id) {
    for (final food in foods) {
      if (food.id == id) {
        return food;
      }
    }

    return null;
  }

  // =========================================================
  // ACCOUNT MANAGEMENT
  // =========================================================

  Future<void> updateAccount({
    required String username,
    required String contactNumber,
    File? newProfilePicture,
  }) async {
    if (_uid.isEmpty) {
      throw StateError('User is not initialized.');
    }

    final updatedProfile = await _userService.updateProfile(
      uid: _uid,
      username: username,
      contactNumber: contactNumber,
      newProfilePicture: newProfilePicture,
    );

    profile = updatedProfile;

    notifyListeners();
  }

  // =========================================================
  // BEST SELLER CALCULATION
  // =========================================================

  // Counts quantities from tickets currently available
  // in this user's order query.

  int orderCountForFood(String foodId) {
    int count = 0;

    for (final ticket in _tickets) {
      for (final item in ticket.items) {
        if (item.foodId == foodId) {
          count += item.quantity;
        }
      }
    }

    return count;
  }

  List<FoodItem> get bestSellerFoods {
    final popularFoods = foods
        .where(
          (food) => orderCountForFood(food.id) > 0,
        )
        .toList();

    popularFoods.sort((a, b) {
      final countA = orderCountForFood(a.id);
      final countB = orderCountForFood(b.id);

      return countB.compareTo(countA);
    });

    return popularFoods.take(3).toList();
  }

  // =========================================================
  // INITIALIZATION
  // =========================================================

  Future<void> initialize(String uid) async {
    if (isInitialized && _uid == uid) return;

    _uid = uid;

    _prefs = await SharedPreferences.getInstance();

    // Load the user's profile before starting the order listener.
    // This allows the ViewModel to identify staff accounts.
    profile = await _userService.fetchProfile(uid);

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

  void _logError(Object error) {
    debugPrint('Firestore error: $error');
  }

  // =========================================================
  // MENU SYNCHRONIZATION
  // =========================================================

  void _listenMenu() {
    _outletsSub = _db
        .collection('outlets')
        .snapshots()
        .listen(
      (snapshot) {
        _outletDocs = snapshot.docs;

        _rebuildMenu();
      },
      onError: _logError,
    );

    _menuSub = _db
        .collectionGroup('menu')
        .snapshots()
        .listen(
      (snapshot) {
        _menuDocs = snapshot.docs;

        _rebuildMenu();
      },
      onError: _logError,
    );
  }

  void _rebuildMenu() {
    final names = <String, String>{};

    // Only active outlets are displayed.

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

      if (outletId == null || outletName == null) {
        continue;
      }

      list.add(
        FoodItem.fromFirestore(
          id: doc.id,
          outletId: outletId,
          outletName: outletName,
          data: doc.data(),
        ),
      );
    }

    list.sort(
      (a, b) => a.name.compareTo(b.name),
    );

    foods = list;

    _rebuildCart();
  }

  // =========================================================
  // CART SYNCHRONIZATION
  // =========================================================

  CollectionReference<Map<String, dynamic>> get _cartCol {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('cart');
  }

  void _listenCart() {
    _cartSub = _cartCol.snapshots().listen(
      (snapshot) {
        _cartQty.clear();

        for (final doc in snapshot.docs) {
          final quantity =
              ((doc.data()['quantity'] ?? 0) as num).toInt();

          if (quantity > 0) {
            _cartQty[doc.id] = quantity;
          }
        }

        _rebuildCart();
      },
      onError: _logError,
    );
  }

  void _rebuildCart() {
    _cart.clear();

    _cartQty.forEach((foodId, quantity) {
      final food = foodById(foodId);

      if (food != null) {
        _cart[foodId] = CartItem(
          food: food,
          quantity: quantity,
        );
      }
    });

    notifyListeners();
  }

  // Updates local state immediately and saves
  // the quantity to Firestore.

  void _setQuantity(String foodId, int quantity) {
    if (quantity <= 0) {
      _cartQty.remove(foodId);

      _cartCol
          .doc(foodId)
          .delete()
          .catchError(_logError);
    } else {
      _cartQty[foodId] = quantity;

      _cartCol
          .doc(foodId)
          .set({
            'foodId': foodId,
            'quantity': quantity,
          })
          .catchError(_logError);
    }

    _rebuildCart();
  }

  // =========================================================
  // ORDER SYNCHRONIZATION
  // =========================================================

  void _listenOrders() {
    // Staff can see all orders.
    // Regular users can only see their own orders.

    final Query<Map<String, dynamic>> query = isStaff
        ? _db.collection('orders')
        : _db
            .collection('orders')
            .where('userId', isEqualTo: _uid);

    _ordersSub = query.snapshots().listen(
      (snapshot) {
        final list = snapshot.docs
            .map(
              (doc) => OrderTicket.fromMap(doc.data()),
            )
            .toList();

        list.sort(
          (a, b) => b.dateCreated.compareTo(a.dateCreated),
        );

        _tickets
          ..clear()
          ..addAll(list);

        notifyListeners();
      },
      onError: _logError,
    );
  }

  // =========================================================
  // FAVORITES
  // =========================================================

  String get _favoritesKey => 'favorites_$_uid';

  void _loadFavorites() {
    final data = _prefs.getString(_favoritesKey);

    if (data == null) return;

    try {
      final List decoded = jsonDecode(data);

      _favorites.addAll(
        decoded.map((id) => id.toString()),
      );
    } catch (error) {
      debugPrint('Unable to load favorites: $error');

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

  // =========================================================
  // TEMPORARY CART
  // =========================================================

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

    _setQuantity(
      item.food.id,
      item.quantity,
    );
  }

  // =========================================================
  // MAIN CART
  // =========================================================

  Future<void> addToCart(FoodItem food) async {
    if (!food.isAvailable) return;

    _setQuantity(
      food.id,
      (_cartQty[food.id] ?? 0) + 1,
    );
  }

  Future<void> increaseQuantity(String foodId) async {
    final quantity = _cartQty[foodId];

    if (quantity == null) return;

    _setQuantity(foodId, quantity + 1);
  }

  Future<void> decreaseQuantity(String foodId) async {
    final quantity = _cartQty[foodId];

    if (quantity == null) return;

    _setQuantity(foodId, quantity - 1);
  }

  Future<void> removeFromCart(String foodId) async {
    _setQuantity(foodId, 0);
  }

  // =========================================================
  // THEME
  // =========================================================

  Future<void> toggleDarkMode(bool value) async {
    isDarkMode = value;

    await AppThemeController.setDarkMode(value);

    notifyListeners();
  }

  // =========================================================
  // ORDER GENERATION AND PAYMENT
  // =========================================================

  Future<OrderTicket?> placeOrder({
    String paymentMethod = counterPayment,
  }) async {
    // Validate the cart.

    if (_cart.isEmpty || hasUnavailableItems) {
      return null;
    }

    // Validate payment selection.

    if (!paymentMethods.contains(paymentMethod)) {
      throw ArgumentError('Invalid payment method.');
    }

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
      paymentMethod: paymentMethod,
    );

    // Save ticket and clear cart in one Firestore batch.

    final batch = _db.batch();

    batch.set(
      _db.collection('orders').doc(ticket.ticketId),
      ticket.toMap(),
    );

    for (final foodId in _cartQty.keys.toList()) {
      batch.delete(
        _cartCol.doc(foodId),
      );
    }

    // Wait for Firestore to confirm the write.
    await batch.commit();

    // Update local application state after successful save.

    _tickets.insert(0, ticket);

    _cartQty.clear();
    _cart.clear();

    notifyListeners();

    return ticket;
  }

  // =========================================================
  // TICKET MANAGEMENT
  // =========================================================

  OrderTicket? _findTicket(String ticketId) {
    for (final ticket in _tickets) {
      if (ticket.ticketId == ticketId) {
        return ticket;
      }
    }

    return null;
  }

  DocumentReference<Map<String, dynamic>> _orderDoc(
    String ticketId,
  ) {
    return _db.collection('orders').doc(ticketId);
  }

  Future<void> cycleTicketStatus(String ticketId) async {
    final ticket = _findTicket(ticketId);

    if (ticket == null || ticket.isArchived) return;

    final currentIndex = ticketStatuses.indexOf(ticket.status);

    final nextIndex = currentIndex == -1
        ? 0
        : (currentIndex + 1) % ticketStatuses.length;

    await updateTicketStatus(
      ticketId,
      ticketStatuses[nextIndex],
    );
  }

  Future<void> updateTicketStatus(
    String ticketId,
    String newStatus,
  ) async {
    final ticket = _findTicket(ticketId);

    if (ticket == null || ticket.isArchived) return;

    if (!ticketStatuses.contains(newStatus)) return;

    await _orderDoc(ticketId).update({
      'status': newStatus,
    });

    ticket.status = newStatus;

    notifyListeners();
  }

  // SOFT DELETE

  Future<void> archiveTicket(String ticketId) async {
    final ticket = _findTicket(ticketId);

    if (ticket == null) return;

    await _orderDoc(ticketId).update({
      'isArchived': true,
    });

    ticket.isArchived = true;

    notifyListeners();
  }

  // RESTORE

  Future<void> restoreTicket(String ticketId) async {
    final ticket = _findTicket(ticketId);

    if (ticket == null) return;

    await _orderDoc(ticketId).update({
      'isArchived': false,
    });

    ticket.isArchived = false;

    notifyListeners();
  }

  // PERMANENT DELETE

  Future<void> deleteTicket(String ticketId) async {
    final ticket = _findTicket(ticketId);

    if (ticket == null) return;

    await _orderDoc(ticketId).delete();

    _tickets.removeWhere(
      (ticket) => ticket.ticketId == ticketId,
    );

    notifyListeners();
  }
}