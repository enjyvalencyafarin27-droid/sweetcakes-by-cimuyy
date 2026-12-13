import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get total => _items.fold(0, (sum, item) => sum + item.subtotal);
  void add(Product product) {
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) { _items[index].quantity++; } else { _items.add(CartItem(product: product)); }
    notifyListeners();
  }
  void increase(Product product) => add(product);
  void decrease(Product product) {
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index < 0) return;
    if (_items[index].quantity > 1) { _items[index].quantity--; } else { _items.removeAt(index); }
    notifyListeners();
  }
  void remove(Product product) { _items.removeWhere((item) => item.product.id == product.id); notifyListeners(); }
  void clear() { _items.clear(); notifyListeners(); }
}
