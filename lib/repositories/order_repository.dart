import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order.dart' as model;
import '../models/product.dart';
import 'product_repository.dart';

class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ProductRepository _productRepository = ProductRepository();
  final String _collection = 'orders';

  // 1. Đặt Hàng (Create Order) (6 điểm)
  Future<String> createOrder(model.Order order) async {
    try {
      // Validate: Kiểm tra stock đủ cho tất cả items
      for (var item in order.items) {
        Product? product = await _productRepository.getProductById(item.productId);
        
        if (product == null) {
          throw 'Sản phẩm ${item.productName} không tồn tại';
        }

        // Validate: stock >= quantity cho mỗi product
        if (product.stock < item.quantity) {
          throw 'Sản phẩm ${product.name} chỉ còn ${product.stock} trong kho, không đủ ${item.quantity}';
        }

        if (!product.isAvailable) {
          throw 'Sản phẩm ${product.name} hiện không còn bán';
        }
      }

      // Tính subtotal
      double calculatedSubtotal = 0;
      for (var item in order.items) {
        calculatedSubtotal += item.subtotal;
      }

      // Validate subtotal
      if ((calculatedSubtotal - order.subtotal).abs() > 0.01) {
        throw 'Tổng tiền không khớp';
      }

      // Validate total = subtotal + shippingFee
      double calculatedTotal = order.subtotal + order.shippingFee;
      if ((calculatedTotal - order.total).abs() > 0.01) {
        throw 'Tổng cộng không khớp';
      }

      // Giảm stock của từng product
      for (var item in order.items) {
        await _productRepository.decreaseStock(item.productId, item.quantity);
      }

      // Tạo order với status = "pending"
      Map<String, dynamic> orderData = order.toMap();
      orderData['status'] = 'pending'; // Đảm bảo status là pending
      orderData['paymentStatus'] = 'pending'; // Đảm bảo payment status là pending

      DocumentReference docRef = await _firestore
          .collection(_collection)
          .add(orderData);

      return docRef.id;
    } catch (e) {
      // Nếu có lỗi, khôi phục lại stock
      for (var item in order.items) {
        try {
          await _productRepository.increaseStock(item.productId, item.quantity);
        } catch (_) {
          // Ignore errors khi restore
        }
      }
      throw 'Lỗi tạo đơn hàng: $e';
    }
  }

  // 2. Cập nhật Trạng thái Đơn hàng (3 điểm)
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      // Lấy thông tin đơn hàng hiện tại
      model.Order? currentOrder = await getOrderById(orderId);
      
      if (currentOrder == null) {
        throw 'Không tìm thấy đơn hàng';
      }

      String oldStatus = currentOrder.status;

      // Nếu cancel: tăng stock lại
      if (status == 'cancelled' && oldStatus != 'cancelled') {
        // Kiểm tra xem có thể hủy không
        if (oldStatus == 'delivered') {
          throw 'Không thể hủy đơn hàng đã giao';
        }

        // Hoàn lại stock
        for (var item in currentOrder.items) {
          await _productRepository.increaseStock(item.productId, item.quantity);
        }

        // Cập nhật payment status thành failed khi hủy
        await _firestore
            .collection(_collection)
            .doc(orderId)
            .update({
              'status': status,
              'paymentStatus': 'failed',
            });
      } else {
        // Cập nhật status bình thường
        await _firestore
            .collection(_collection)
            .doc(orderId)
            .update({'status': status});
      }
    } catch (e) {
      throw 'Lỗi cập nhật trạng thái: $e';
    }
  }

  // Cập nhật payment status
  Future<void> updatePaymentStatus(String orderId, String paymentStatus) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(orderId)
          .update({'paymentStatus': paymentStatus});
    } catch (e) {
      throw 'Lỗi cập nhật thanh toán: $e';
    }
  }

  // 3. Lấy đơn hàng của Customer (2 điểm)
  Future<List<model.Order>> getOrdersByCustomer(String customerId) async {
    try {
      // Sắp xếp theo orderDate giảm dần
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('customerId', isEqualTo: customerId)
          .orderBy('orderDate', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => model.Order.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Lỗi lấy đơn hàng của customer: $e';
    }
  }

  // Stream version - lấy tất cả đơn của customer, filter + sort ở client
  Stream<List<model.Order>> getOrdersByCustomerStream(String customerId) {
    return _firestore
        .collection(_collection)
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map((snapshot) {
          final orders = snapshot.docs
              .map((doc) => model.Order.fromFirestore(doc))
              .toList();
          // Sort theo orderDate giảm dần ở client
          orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
          return orders;
        });
  }

  // 4. Lấy đơn hàng theo Trạng thái (2 điểm)
  Future<List<model.Order>> getOrdersByStatus(String status) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('status', isEqualTo: status)
          .orderBy('orderDate', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => model.Order.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Lỗi lấy đơn hàng theo trạng thái: $e';
    }
  }

  // Stream version
  Stream<List<model.Order>> getOrdersByStatusStream(String status) {
    return _firestore
        .collection(_collection)
        .where('status', isEqualTo: status)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => model.Order.fromFirestore(doc))
            .toList());
  }

  // 5. Lấy đơn hàng theo ID (1 điểm)
  Future<model.Order?> getOrderById(String orderId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(orderId)
          .get();

      if (doc.exists) {
        return model.Order.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw 'Lỗi lấy thông tin đơn hàng: $e';
    }
  }

  // Lấy tất cả đơn hàng (cho admin)
  Future<List<model.Order>> getAllOrders() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .orderBy('orderDate', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => model.Order.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Lỗi lấy tất cả đơn hàng: $e';
    }
  }

  // Stream version
  Stream<List<model.Order>> getAllOrdersStream() {
    return _firestore
        .collection(_collection)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => model.Order.fromFirestore(doc))
            .toList());
  }

  // Lấy đơn hàng đang xử lý của customer
  Future<List<model.Order>> getPendingOrdersByCustomer(String customerId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('customerId', isEqualTo: customerId)
          .where('status', whereIn: ['pending', 'confirmed', 'processing', 'shipped'])
          .orderBy('orderDate', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => model.Order.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Lỗi lấy đơn hàng đang xử lý: $e';
    }
  }

  // Lấy đơn hàng đã hoàn thành của customer
  Future<List<model.Order>> getCompletedOrdersByCustomer(String customerId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('customerId', isEqualTo: customerId)
          .where('status', whereIn: ['delivered', 'cancelled'])
          .orderBy('orderDate', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => model.Order.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Lỗi lấy đơn hàng đã hoàn thành: $e';
    }
  }

  // Update order
  Future<void> updateOrder(model.Order order) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(order.orderId)
          .update(order.toMap());
    } catch (e) {
      throw 'Lỗi cập nhật đơn hàng: $e';
    }
  }

  // Delete order (admin only)
  Future<void> deleteOrder(String orderId) async {
    try {
      // Lấy thông tin order trước khi xóa
      model.Order? order = await getOrderById(orderId);
      
      if (order != null && order.status != 'cancelled') {
        // Hoàn lại stock nếu chưa hủy
        for (var item in order.items) {
          await _productRepository.increaseStock(item.productId, item.quantity);
        }
      }

      await _firestore
          .collection(_collection)
          .doc(orderId)
          .delete();
    } catch (e) {
      throw 'Lỗi xóa đơn hàng: $e';
    }
  }

  // Lấy thống kê đơn hàng của customer
  Future<Map<String, dynamic>> getCustomerOrderStats(String customerId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('customerId', isEqualTo: customerId)
          .get();

      int totalOrders = snapshot.docs.length;
      double totalSpent = 0;
      int completedOrders = 0;
      int pendingOrders = 0;
      int cancelledOrders = 0;

      for (var doc in snapshot.docs) {
        model.Order order = model.Order.fromFirestore(doc);
        totalSpent += order.total;
        
        if (order.status == 'delivered') {
          completedOrders++;
        } else if (order.status == 'cancelled') {
          cancelledOrders++;
        } else {
          pendingOrders++;
        }
      }

      return {
        'totalOrders': totalOrders,
        'totalSpent': totalSpent,
        'completedOrders': completedOrders,
        'pendingOrders': pendingOrders,
        'cancelledOrders': cancelledOrders,
      };
    } catch (e) {
      throw 'Lỗi lấy thống kê: $e';
    }
  }

  // Lấy thống kê tổng quát (admin)
  Future<Map<String, dynamic>> getOverallStats() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .get();

      int totalOrders = snapshot.docs.length;
      double totalRevenue = 0;
      Map<String, int> statusCount = {};

      for (var doc in snapshot.docs) {
        model.Order order = model.Order.fromFirestore(doc);
        
        if (order.status == 'delivered') {
          totalRevenue += order.total;
        }

        statusCount[order.status] = (statusCount[order.status] ?? 0) + 1;
      }

      return {
        'totalOrders': totalOrders,
        'totalRevenue': totalRevenue,
        'statusCount': statusCount,
      };
    } catch (e) {
      throw 'Lỗi lấy thống kê tổng quát: $e';
    }
  }
}
