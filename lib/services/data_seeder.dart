import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class DataSeeder {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Seed products data
  Future<void> seedProducts() async {
    try {
      // Danh sách sản phẩm mẫu
      List<Product> products = [
        // Sản phẩm 1: iPhone 15 Pro Max
        Product(
          productId: '',
          name: 'iPhone 15 Pro Max',
          description: 'Smartphone cao cấp với chip A17 Pro, camera 48MP, màn hình Super Retina XDR 6.7 inch',
          price: 29990000,
          category: 'Electronics',
          brand: 'Apple',
          stock: 50,
          imageUrl: 'https://cdn.tgdd.vn/Products/Images/42/305658/iphone-15-pro-max-blue-thumbnew-600x600.jpg',
          rating: 4.8,
          reviewCount: 1250,
          isAvailable: true,
          createdAt: DateTime.now(),
        ),

        // Sản phẩm 2: Samsung Galaxy S24 Ultra
        Product(
          productId: '',
          name: 'Samsung Galaxy S24 Ultra',
          description: 'Flagship Android với bút S Pen, camera 200MP, chip Snapdragon 8 Gen 3',
          price: 28990000,
          category: 'Electronics',
          brand: 'Samsung',
          stock: 35,
          imageUrl: 'https://cdn.tgdd.vn/Products/Images/42/307174/samsung-galaxy-s24-ultra-grey-thumbnew-600x600.jpg',
          rating: 4.7,
          reviewCount: 980,
          isAvailable: true,
          createdAt: DateTime.now(),
        ),

        // Sản phẩm 3: MacBook Pro 16 M3
        Product(
          productId: '',
          name: 'MacBook Pro 16 M3 Pro',
          description: 'Laptop chuyên nghiệp cho developer, chip M3 Pro, RAM 18GB, SSD 512GB',
          price: 65990000,
          category: 'Electronics',
          brand: 'Apple',
          stock: 20,
          imageUrl: 'https://cdn.tgdd.vn/Products/Images/44/309016/macbook-pro-16-inch-m3-pro-2023-black-thumb-600x600.jpg',
          rating: 4.9,
          reviewCount: 567,
          isAvailable: true,
          createdAt: DateTime.now(),
        ),

        // Sản phẩm 4: Áo thun nam basic
        Product(
          productId: '',
          name: 'Áo thun nam basic',
          description: 'Áo thun cotton 100% thoáng mát, form regular fit, nhiều màu sắc',
          price: 199000,
          category: 'Clothing',
          brand: 'Local Brand',
          stock: 100,
          imageUrl: 'https://salt.tikicdn.com/cache/750x750/ts/product/ca/28/db/49e4b5f888e885cc92ea303c7fa5e9a0.jpg',
          rating: 4.5,
          reviewCount: 2340,
          isAvailable: true,
          createdAt: DateTime.now(),
        ),

        // Sản phẩm 5: Sách Sapiens
        Product(
          productId: '',
          name: 'Sách: Sapiens - Lược Sử Loài Người',
          description: 'Bestseller về lịch sử nhân loại của tác giả Yuval Noah Harari',
          price: 189000,
          category: 'Books',
          brand: 'NXB Trẻ',
          stock: 75,
          imageUrl: 'https://salt.tikicdn.com/cache/750x750/ts/product/ee/90/e1/dfe6b0bddef5c72bc14c40a0609e5a2c.jpg',
          rating: 4.9,
          reviewCount: 4521,
          isAvailable: true,
          createdAt: DateTime.now(),
        ),

        // Thêm sản phẩm 6: iPad Pro
        Product(
          productId: '',
          name: 'iPad Pro 11 M2',
          description: 'Máy tính bảng cao cấp với chip M2, màn hình Liquid Retina 11 inch',
          price: 22990000,
          category: 'Electronics',
          brand: 'Apple',
          stock: 30,
          imageUrl: 'https://cdn.tgdd.vn/Products/Images/522/325531/ipad-pro-11-inch-m2-wifi-128gb-2024-grey-thumb-600x600.jpg',
          rating: 4.8,
          reviewCount: 890,
          isAvailable: true,
          createdAt: DateTime.now(),
        ),

        // Sản phẩm 7: Quần jeans nam
        Product(
          productId: '',
          name: 'Quần jeans nam slim fit',
          description: 'Quần jeans cao cấp, vải denim co giãn, form slim fit',
          price: 450000,
          category: 'Clothing',
          brand: 'Levi\'s',
          stock: 60,
          imageUrl: 'https://salt.tikicdn.com/cache/750x750/ts/product/a6/4d/f6/8a3d9e7c5e9e4c8f7d6e5f4a3b2c1d0e.jpg',
          rating: 4.6,
          reviewCount: 1567,
          isAvailable: true,
          createdAt: DateTime.now(),
        ),

        // Sản phẩm 8: Tai nghe AirPods
        Product(
          productId: '',
          name: 'AirPods Pro 2',
          description: 'Tai nghe true wireless với chống ồn chủ động, chip H2',
          price: 6490000,
          category: 'Electronics',
          brand: 'Apple',
          stock: 45,
          imageUrl: 'https://cdn.tgdd.vn/Products/Images/54/289780/airpods-pro-2-usb-c-thumb-600x600.jpg',
          rating: 4.7,
          reviewCount: 2134,
          isAvailable: true,
          createdAt: DateTime.now(),
        ),

        // Sản phẩm 9: Sách Clean Code
        Product(
          productId: '',
          name: 'Sách: Clean Code',
          description: 'Cẩm nang viết code sạch cho lập trình viên chuyên nghiệp',
          price: 250000,
          category: 'Books',
          brand: 'NXB Lao Động',
          stock: 40,
          imageUrl: 'https://salt.tikicdn.com/cache/750x750/ts/product/91/46/00/914600a9d5cb7372bd60e1df0d1c89bf.jpg',
          rating: 4.9,
          reviewCount: 876,
          isAvailable: true,
          createdAt: DateTime.now(),
        ),

        // Sản phẩm 10: Đồ chơi LEGO
        Product(
          productId: '',
          name: 'LEGO City Police Station',
          description: 'Bộ đồ chơi lắp ráp LEGO chủ đề cảnh sát, 743 chi tiết',
          price: 1890000,
          category: 'Toys',
          brand: 'LEGO',
          stock: 25,
          imageUrl: 'https://salt.tikicdn.com/cache/750x750/ts/product/3a/c1/85/3ac1859e1d6f4e8b9c7d8e9f0a1b2c3d.jpg',
          rating: 4.8,
          reviewCount: 456,
          isAvailable: true,
          createdAt: DateTime.now(),
        ),
      ];

      // Thêm từng sản phẩm vào Firestore
      int count = 0;
      for (var product in products) {
        await _firestore.collection('products').add(product.toMap());
        count++;
        print('✅ Đã thêm sản phẩm $count: ${product.name}');
      }

      print('\n🎉 Đã thêm thành công $count sản phẩm vào Firestore!');
    } catch (e) {
      print('❌ Lỗi khi seed dữ liệu: $e');
      throw e;
    }
  }

  // Xóa tất cả sản phẩm (dùng khi cần reset data)
  Future<void> clearProducts() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('products').get();
      
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
      
      print('🗑️ Đã xóa ${snapshot.docs.length} sản phẩm');
    } catch (e) {
      print('❌ Lỗi khi xóa sản phẩm: $e');
      throw e;
    }
  }

  // Reset và seed lại (xóa hết rồi thêm mới)
  Future<void> resetAndSeed() async {
    try {
      print('🔄 Đang xóa dữ liệu cũ...');
      await clearProducts();
      
      print('\n📝 Đang thêm dữ liệu mới...');
      await seedProducts();
      
      print('\n✅ Hoàn thành reset và seed dữ liệu!');
    } catch (e) {
      print('❌ Lỗi: $e');
      throw e;
    }
  }
}
