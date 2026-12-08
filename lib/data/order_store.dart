import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog.dart';

/// A wrapped, placed order.
@immutable
class Order {
  const Order({
    required this.number,
    required this.breadId,
    required this.ingredientIds,
    required this.shade,
    required this.topSlice,
    required this.total,
    required this.placedAt,
    required this.pickupAt,
  });

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        number: j['n'] as int,
        breadId: j['b'] as String,
        ingredientIds: (j['i'] as List).cast<String>(),
        shade: ToastShade.values[j['s'] as int],
        topSlice: j['t'] as bool,
        total: (j['p'] as num).toDouble(),
        placedAt: DateTime.parse(j['at'] as String),
        pickupAt: DateTime.parse(j['pu'] as String),
      );

  final int number;
  final String breadId;
  final List<String> ingredientIds;
  final ToastShade shade;
  final bool topSlice;
  final double total;
  final DateTime placedAt;
  final DateTime pickupAt;

  Bread get bread => Catalog.bread(breadId);
  List<Ingredient> get ingredients => ingredientIds.map(Catalog.ingredient).toList();
  String get label => 'N° ${number.toString().padLeft(3, '0')}';

  Map<String, dynamic> toJson() => {
        'n': number,
        'b': breadId,
        'i': ingredientIds,
        's': shade.index,
        't': topSlice,
        'p': total,
        'at': placedAt.toIso8601String(),
        'pu': pickupAt.toIso8601String(),
      };
}

/// Order history, the running order number and the customer's name.
class OrderStore extends ChangeNotifier {
  OrderStore(this._prefs) {
    _nextNumber = _prefs?.getInt(_kNext) ?? 42;
    _name = _prefs?.getString(_kName) ?? '';
    final raw = _prefs?.getString(_kOrders);
    if (raw != null) {
      try {
        _orders.addAll((jsonDecode(raw) as List).map((e) => Order.fromJson(e as Map<String, dynamic>)));
      } catch (_) {
        // Corrupt history is dropped rather than crashing the app.
      }
    }
  }

  static const _kOrders = 'gs.orders';
  static const _kNext = 'gs.nextOrder';
  static const _kName = 'gs.name';

  final SharedPreferences? _prefs;
  final List<Order> _orders = [];
  late int _nextNumber;
  late String _name;

  List<Order> get orders => List.unmodifiable(_orders);
  int get nextNumber => _nextNumber;
  String get name => _name;
  String get greetingName => _name.trim().isEmpty ? 'friend' : _name.trim();

  double get lifetimeSpend => _orders.fold(0, (s, o) => s + o.total);

  /// Most ordered ingredient, or null with no history.
  Ingredient? get favourite {
    final counts = <String, int>{};
    for (final o in _orders) {
      for (final id in o.ingredientIds) {
        counts[id] = (counts[id] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return null;
    final top = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return Catalog.ingredient(top.key);
  }

  void setName(String value) {
    _name = value;
    _prefs?.setString(_kName, value);
    notifyListeners();
  }

  Order place({
    required Bread bread,
    required List<Ingredient> items,
    required ToastShade shade,
    required bool topSlice,
    DateTime? now,
  }) {
    final at = now ?? DateTime.now();
    final order = Order(
      number: _nextNumber,
      breadId: bread.id,
      ingredientIds: items.map((i) => i.id).toList(),
      shade: shade,
      topSlice: topSlice,
      total: Catalog.priceOf(bread, items, topSlice: topSlice),
      placedAt: at,
      pickupAt: at.add(const Duration(minutes: 12)),
    );
    _orders.insert(0, order);
    _nextNumber++;
    _persist();
    notifyListeners();
    return order;
  }

  void remove(Order order) {
    _orders.remove(order);
    _persist();
    notifyListeners();
  }

  void restore(Order order, int index) {
    _orders.insert(index.clamp(0, _orders.length), order);
    _persist();
    notifyListeners();
  }

  void clear() {
    _orders.clear();
    _persist();
    notifyListeners();
  }

  void _persist() {
    _prefs?.setString(_kOrders, jsonEncode(_orders.map((o) => o.toJson()).toList()));
    _prefs?.setInt(_kNext, _nextNumber);
  }
}
