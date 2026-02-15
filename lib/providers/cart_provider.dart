import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];
  
  List<CartItemModel> get items => List.unmodifiable(_items);
  
  int get itemCount => _items.length;
  
  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);
  
  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  
  double get tax => subtotal * 0.08;
  
  double get shipping => subtotal > 100 ? 0.0 : 9.99;
  
  double get total => subtotal + tax + shipping;
  
  bool get isEmpty => _items.isEmpty;
  
  bool isInCart(String productId) {
    return _items.any((item) => item.product.id == productId);
  }
  
  int getQuantity(String productId) {
    final item = _items.where((item) => item.product.id == productId).firstOrNull;
    return item?.quantity ?? 0;
  }
  
  void addToCart(ProductModel product, {int quantity = 1}) {
    final existingIndex = _items.indexWhere((item) => item.product.id == product.id);
    
    if (existingIndex != -1) {
      final newQuantity = _items[existingIndex].quantity + quantity;
      if (newQuantity <= product.stock) {
        _items[existingIndex].quantity = newQuantity;
        notifyListeners();
      }
    } else {
      if (quantity <= product.stock) {
        _items.add(CartItemModel(product: product, quantity: quantity));
        notifyListeners();
      }
    }
  }
  
  void removeFromCart(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }
  
  void updateQuantity(String productId, int quantity) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else if (quantity <= _items[index].product.stock) {
        _items[index].quantity = quantity;
      }
      notifyListeners();
    }
  }
  
  void incrementQuantity(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1 && _items[index].quantity < _items[index].product.stock) {
      _items[index].quantity++;
      notifyListeners();
    }
  }
  
  void decrementQuantity(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }
  
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}