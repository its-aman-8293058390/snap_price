import 'package:hive_flutter/hive_flutter.dart';
import '../models/product.dart';

class StorageService {
  static const String historyBoxName = 'history';
  static const String wishlistBoxName = 'wishlist';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(ProductAdapter()); // Make sure to generate the adapter
    await Hive.openBox<Product>(historyBoxName);
    await Hive.openBox<Product>(wishlistBoxName);
  }

  // History operations
  Box<Product> get historyBox => Hive.box<Product>(historyBoxName);

  Future<void> addToHistory(Product product) async {
    await historyBox.add(product);
  }

  Future<void> clearHistory() async {
    await historyBox.clear();
  }

  // Wishlist operations
  Box<Product> get wishlistBox => Hive.box<Product>(wishlistBoxName);

  Future<void> toggleWishlist(Product product) async {
    if (isInWishlist(product.barcode)) {
      await wishlistBox.delete(product.barcode);
    } else {
      await wishlistBox.put(product.barcode, product.copyWith(isWishlisted: true));
    }
  }

  bool isInWishlist(String barcode) {
    return wishlistBox.containsKey(barcode);
  }
}
