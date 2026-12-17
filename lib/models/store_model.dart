import 'package:flutter/foundation.dart';

import 'book.dart';

class IkapiStoreModel extends ChangeNotifier {
  final Set<String> _favorites = {};
  final Map<String, int> _cart = {};
  Set<String> get favoriteIds => Set.unmodifiable(_favorites);
  Map<String, int> get cart => Map.unmodifiable(_cart);
  int get cartCount => _cart.values.fold(0, (sum, value) => sum + value);
  bool isFavorite(String id) => _favorites.contains(id);
  List<Book> get favorites =>
      demoBooks.where((book) => _favorites.contains(book.id)).toList();
  void toggleFavorite(String id) {
    if (!_favorites.add(id)) _favorites.remove(id);
    notifyListeners();
  }

  void addToCart(String id) {
    _cart.update(id, (quantity) => quantity + 1, ifAbsent: () => 1);
    notifyListeners();
  }

  void removeFromCart(String id) {
    _cart.remove(id);
    notifyListeners();
  }
}
