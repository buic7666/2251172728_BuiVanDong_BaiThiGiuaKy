import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'products';

  // Get all products
  Stream<List<Product>> getAllProducts() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromFirestore(doc))
            .toList());
  }

  // Get products by category
  Stream<List<Product>> getProductsByCategory(String category) {
    return _firestore
        .collection(_collection)
        .where('category', isEqualTo: category)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromFirestore(doc))
            .toList());
  }

  // Get available products only
  Stream<List<Product>> getAvailableProducts() {
    return _firestore
        .collection(_collection)
        .where('isAvailable', isEqualTo: true)
        .where('stock', isGreaterThan: 0)
        .orderBy('stock')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromFirestore(doc))
            .toList());
  }

  // Get product by ID
  Future<Product?> getProductById(String productId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(productId)
          .get();

      if (doc.exists) {
        return Product.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw 'Lỗi lấy thông tin sản phẩm: $e';
    }
  }

  // Search products by name
  Stream<List<Product>> searchProducts(String query) {
    return _firestore
        .collection(_collection)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromFirestore(doc))
            .where((product) => product.name.toLowerCase().contains(query.toLowerCase()))
            .toList());
  }

  // Add new product (for admin)
  Future<String> addProduct(Product product) async {
    try {
      DocumentReference docRef = await _firestore
          .collection(_collection)
          .add(product.toMap());
      return docRef.id;
    } catch (e) {
      throw 'Lỗi thêm sản phẩm: $e';
    }
  }

  // Update product
  Future<void> updateProduct(Product product) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(product.productId)
          .update(product.toMap());
    } catch (e) {
      throw 'Lỗi cập nhật sản phẩm: $e';
    }
  }

  // Update product stock
  Future<void> updateStock(String productId, int newStock) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(productId)
          .update({'stock': newStock});
    } catch (e) {
      throw 'Lỗi cập nhật kho: $e';
    }
  }

  // Decrease stock when order is placed
  Future<void> decreaseStock(String productId, int quantity) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(productId)
          .get();

      if (doc.exists) {
        Product product = Product.fromFirestore(doc);
        int newStock = product.stock - quantity;
        
        if (newStock < 0) {
          throw 'Không đủ hàng trong kho';
        }

        await _firestore
            .collection(_collection)
            .doc(productId)
            .update({
              'stock': newStock,
              'isAvailable': newStock > 0,
            });
      }
    } catch (e) {
      throw 'Lỗi giảm kho: $e';
    }
  }

  // Increase stock when order is cancelled
  Future<void> increaseStock(String productId, int quantity) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(productId)
          .get();

      if (doc.exists) {
        Product product = Product.fromFirestore(doc);
        int newStock = product.stock + quantity;

        await _firestore
            .collection(_collection)
            .doc(productId)
            .update({
              'stock': newStock,
              'isAvailable': true,
            });
      }
    } catch (e) {
      throw 'Lỗi tăng kho: $e';
    }
  }

  // Delete product
  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(productId)
          .delete();
    } catch (e) {
      throw 'Lỗi xóa sản phẩm: $e';
    }
  }

  // Get top rated products
  Stream<List<Product>> getTopRatedProducts({int limit = 10}) {
    return _firestore
        .collection(_collection)
        .where('isAvailable', isEqualTo: true)
        .orderBy('rating', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromFirestore(doc))
            .toList());
  }

  // Get featured products (newest)
  Stream<List<Product>> getFeaturedProducts({int limit = 10}) {
    return _firestore
        .collection(_collection)
        .where('isAvailable', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromFirestore(doc))
            .toList());
  }
}
