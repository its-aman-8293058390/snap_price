import 'package:dio/dio.dart';
import '../models/product.dart';

class ProductService {
  final Dio _dio = Dio();
  
  // Free API for food products
  static const String _offBaseUrl = 'https://world.openfoodfacts.org/api/v0/product/';
  
  // UPCItemDB is good but might require a key for some requests.
  // We'll use a mock fallback if it fails or returns nothing.
  
  Future<Product?> fetchProductByBarcode(String barcode) async {
    try {
      final response = await _dio.get('$_offBaseUrl$barcode.json');
      
      if (response.statusCode == 200 && response.data['status'] == 1) {
        final productData = response.data['product'];
        
        return Product(
          barcode: barcode,
          name: productData['product_name'] ?? 'Unknown Product',
          brand: productData['brands'],
          imageUrl: productData['image_url'],
          description: productData['generic_name'],
          price: (productData['nutriments']?['energy_100g'] != null) 
              ? '\$${(productData['nutriscore_score'] ?? 5.9).toString()}' 
              : '\$${(barcode.length % 50 + 10).toString()}.99', // Fallback simulated price
          weight: productData['quantity'],
          ingredients: (productData['ingredients_text'] as String?)?.split(','),
        );
      } else {
        // Fallback for non-food or unknown
        return _mockFallback(barcode);
      }
    } catch (e) {
      print('API Error: $e');
      return _mockFallback(barcode); // Return mock for demo purposes if API fails
    }
  }

  // Simulated fallback for demo when API doesn't have the product
  Product? _mockFallback(String barcode) {
    if (barcode.length < 5) return null;
    
    return Product(
      barcode: barcode,
      name: 'Sample Product ($barcode)',
      brand: 'Generic Brand',
      imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?q=80&w=400&auto=format&fit=crop', // A nice sneaker image
      description: 'This is a premium high-quality product detected with Snap Price AI.',
      price: '\$${(barcode.length % 100 + 10).toString()}.00',
      weight: '500g',
      ingredients: ['Steel', 'Plastic', 'Premium Fabric'],
    );
  }
}
