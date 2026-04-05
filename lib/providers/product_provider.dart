import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../services/ml_service.dart';
import '../services/storage_service.dart';

class ProductProvider with ChangeNotifier {
  final ProductService _productService = ProductService();
  final MLService _mlService = MLService();
  final StorageService _storageService = StorageService();

  Product? _currentProduct;
  bool _isProcessing = false;
  String _processingStep = '';

  Product? get currentProduct => _currentProduct;
  bool get isProcessing => _isProcessing;
  String get processingStep => _processingStep;

  List<Product> get history => _storageService.historyBox.values.toList().reversed.toList();
  List<Product> get wishlist => _storageService.wishlistBox.values.toList().reversed.toList();

  Future<void> processBarcode(String barcode) async {
    _startProcessing('Searching product database...');
    final product = await _productService.fetchProductByBarcode(barcode);
    if (product != null) {
      _currentProduct = product;
      _addToHistory(product);
    }
    _stopProcessing();
  }

  Future<void> processImage(File imageFile) async {
    _startProcessing('Identifying product from image...');
    
    // Step 1: Try OCR
    _processingStep = 'Running OCR...';
    String recognizedText = await _mlService.recognizeText(imageFile);
    print('OCR Result: $recognizedText');
    
    // Step 2: Try Image Labeling
    _processingStep = 'Labeling image...';
    List<String> labels = await _mlService.labelImage(imageFile);
    print('Labels: $labels');
    
    // Step 3: Mock search logic for image-based detection
    // In a real app, we would query a backend with labels/OCR text
    _processingStep = 'Fetching details...';
    await Future.delayed(const Duration(seconds: 2));
    
    _currentProduct = Product(
      barcode: 'IMG-${DateTime.now().millisecond}',
      name: labels.isNotEmpty ? labels.first : recognizedText.split('\n').first,
      brand: 'Detected with Snap Price',
      imageUrl: null, // We could upload the original image to storage
      description: 'Automatically recognized using AI and OCR.',
      price: '\$99.99', // Simulating price detection
      weight: 'Unknown',
      ingredients: [],
    );
    
    _addToHistory(_currentProduct!);
    _stopProcessing();
  }

  void toggleWishlist(Product product) {
    _storageService.toggleWishlist(product);
    notifyListeners();
  }

  bool isProductWishlisted(String barcode) {
    return _storageService.isInWishlist(barcode);
  }

  void _startProcessing(String step) {
    _isProcessing = true;
    _processingStep = step;
    notifyListeners();
  }

  void _stopProcessing() {
    _isProcessing = false;
    _processingStep = '';
    notifyListeners();
  }

  void _addToHistory(Product product) {
    _storageService.addToHistory(product);
    notifyListeners();
  }

  void clearHistory() {
    _storageService.clearHistory();
    notifyListeners();
  }

  @override
  void dispose() {
    _mlService.dispose();
    super.dispose();
  }
}
