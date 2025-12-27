import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'products';

  // 1. Thêm Product (3 điểm)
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

  // 2. Lấy Product theo ID (2 điểm)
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
      throw 'Lỗi lấy sản phẩm: $e';
    }
  }

  // 3. Lấy tất cả Products (2 điểm)
  Future<List<Product>> getAllProducts() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Lỗi lấy danh sách sản phẩm: $e';
    }
  }

  // Stream version
  Stream<List<Product>> getAllProductsStream() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromFirestore(doc))
            .toList());
  }

  // 4. Tìm kiếm Products (4 điểm) - Tìm trong name, description, brand
  Future<List<Product>> searchProducts(String query) async {
    try {
      if (query.isEmpty) {
        return await getAllProducts();
      }

      // Lấy tất cả products vì Firestore không hỗ trợ full-text search
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .get();

      String queryLower = query.toLowerCase();

      // Filter trong client
      return snapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .where((product) =>
              product.name.toLowerCase().contains(queryLower) ||
              product.description.toLowerCase().contains(queryLower) ||
              product.brand.toLowerCase().contains(queryLower))
          .toList();
    } catch (e) {
      throw 'Lỗi tìm kiếm sản phẩm: $e';
    }
  }

  // Tìm kiếm nâng cao với nhiều tiêu chí
  Future<List<Product>> advancedSearch({
    String? name,
    String? brand,
    String? category,
    double? minPrice,
    double? maxPrice,
    double? minRating,
  }) async {
    try {
      Query query = _firestore.collection(_collection);

      // Filter theo category
      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }

      // Filter theo brand
      if (brand != null && brand.isNotEmpty) {
        query = query.where('brand', isEqualTo: brand);
      }

      QuerySnapshot snapshot = await query.get();
      List<Product> products = snapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();

      // Client-side filtering
      if (name != null && name.isNotEmpty) {
        products = products.where((p) =>
            p.name.toLowerCase().contains(name.toLowerCase())).toList();
      }

      if (minPrice != null) {
        products = products.where((p) => p.price >= minPrice).toList();
      }

      if (maxPrice != null) {
        products = products.where((p) => p.price <= maxPrice).toList();
      }

      if (minRating != null) {
        products = products.where((p) => p.rating >= minRating).toList();
      }

      return products;
    } catch (e) {
      throw 'Lỗi tìm kiếm nâng cao: $e';
    }
  }

  // 5. Lọc Products theo Category (2 điểm)
  Future<List<Product>> getProductsByCategory(String category) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('category', isEqualTo: category)
          .where('isAvailable', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Lỗi lọc sản phẩm theo category: $e';
    }
  }

  // Stream version
  Stream<List<Product>> getProductsByCategoryStream(String category) {
    return _firestore
        .collection(_collection)
        .where('category', isEqualTo: category)
        .where('isAvailable', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromFirestore(doc))
            .toList());
  }

  // 6. Cập nhật Product (1 điểm)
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

  // Update từng field
  Future<void> updateProductFields(
    String productId,
    Map<String, dynamic> fields,
  ) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(productId)
          .update(fields);
    } catch (e) {
      throw 'Lỗi cập nhật thông tin sản phẩm: $e';
    }
  }

  // Xóa product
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

  // Cập nhật stock
  Future<void> updateStock(String productId, int newStock) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(productId)
          .update({
            'stock': newStock,
            'isAvailable': newStock > 0,
          });
    } catch (e) {
      throw 'Lỗi cập nhật kho: $e';
    }
  }

  // Giảm stock
  Future<void> decreaseStock(String productId, int quantity) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(productId)
          .get();

      if (!doc.exists) {
        throw 'Sản phẩm không tồn tại';
      }

      Product product = Product.fromFirestore(doc);
      int newStock = product.stock - quantity;

      if (newStock < 0) {
        throw 'Không đủ hàng trong kho';
      }

      await updateStock(productId, newStock);
    } catch (e) {
      throw 'Lỗi giảm kho: $e';
    }
  }

  // Tăng stock
  Future<void> increaseStock(String productId, int quantity) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(productId)
          .get();

      if (!doc.exists) {
        throw 'Sản phẩm không tồn tại';
      }

      Product product = Product.fromFirestore(doc);
      int newStock = product.stock + quantity;

      await updateStock(productId, newStock);
    } catch (e) {
      throw 'Lỗi tăng kho: $e';
    }
  }

  // Lấy sản phẩm available
  Future<List<Product>> getAvailableProducts() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('isAvailable', isEqualTo: true)
          .where('stock', isGreaterThan: 0)
          .orderBy('stock')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Lỗi lấy sản phẩm còn hàng: $e';
    }
  }

  // Lấy top rated products
  Future<List<Product>> getTopRatedProducts({int limit = 10}) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('isAvailable', isEqualTo: true)
          .orderBy('rating', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Lỗi lấy sản phẩm đánh giá cao: $e';
    }
  }

  // Lấy featured products (mới nhất)
  Future<List<Product>> getFeaturedProducts({int limit = 10}) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('isAvailable', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Lỗi lấy sản phẩm mới: $e';
    }
  }

  // Lấy products theo khoảng giá
  Future<List<Product>> getProductsByPriceRange(
    double minPrice,
    double maxPrice,
  ) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('isAvailable', isEqualTo: true)
          .where('price', isGreaterThanOrEqualTo: minPrice)
          .where('price', isLessThanOrEqualTo: maxPrice)
          .orderBy('price')
          .get();

      return snapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Lỗi lọc theo giá: $e';
    }
  }

  // Lấy tất cả brands
  Future<List<String>> getAllBrands() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .get();

      Set<String> brands = {};
      for (var doc in snapshot.docs) {
        Product product = Product.fromFirestore(doc);
        brands.add(product.brand);
      }

      return brands.toList()..sort();
    } catch (e) {
      throw 'Lỗi lấy danh sách brands: $e';
    }
  }

  // Lấy tất cả categories
  Future<List<String>> getAllCategories() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .get();

      Set<String> categories = {};
      for (var doc in snapshot.docs) {
        Product product = Product.fromFirestore(doc);
        categories.add(product.category);
      }

      return categories.toList()..sort();
    } catch (e) {
      throw 'Lỗi lấy danh sách categories: $e';
    }
  }
}
