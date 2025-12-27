import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order.dart' as model;
import 'product_service.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ProductService _productService = ProductService();
  final String _collection = 'orders';

  // Create new order
  Future<String> createOrder(model.Order order) async {
    try {
      // Check stock availability and decrease stock for each item
      for (var item in order.items) {
        await _productService.decreaseStock(item.productId, item.quantity);
      }

      // Create order document
      DocumentReference docRef = await _firestore
          .collection(_collection)
          .add(order.toMap());

      return docRef.id;
    } catch (e) {
      // If error, restore stock
      for (var item in order.items) {
        try {
          await _productService.increaseStock(item.productId, item.quantity);
        } catch (_) {}
      }
      throw 'Lỗi tạo đơn hàng: $e';
    }
  }

  // Get orders by customer ID
  Stream<List<model.Order>> getOrdersByCustomer(String customerId) {
    return _firestore
        .collection(_collection)
        .where('customerId', isEqualTo: customerId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => model.Order.fromFirestore(doc))
            .toList());
  }

  // Get order by ID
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

  // Update order status
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(orderId)
          .update({'status': newStatus});
    } catch (e) {
      throw 'Lỗi cập nhật trạng thái: $e';
    }
  }

  // Update payment status
  Future<void> updatePaymentStatus(String orderId, String newPaymentStatus) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(orderId)
          .update({'paymentStatus': newPaymentStatus});
    } catch (e) {
      throw 'Lỗi cập nhật thanh toán: $e';
    }
  }

  // Cancel order
  Future<void> cancelOrder(String orderId) async {
    try {
      // Get order details
      model.Order? order = await getOrderById(orderId);
      
      if (order == null) {
        throw 'Không tìm thấy đơn hàng';
      }

      if (order.status == 'delivered' || order.status == 'cancelled') {
        throw 'Không thể hủy đơn hàng này';
      }

      // Restore stock for each item
      for (var item in order.items) {
        await _productService.increaseStock(item.productId, item.quantity);
      }

      // Update order status
      await _firestore
          .collection(_collection)
          .doc(orderId)
          .update({
            'status': 'cancelled',
            'paymentStatus': 'failed',
          });
    } catch (e) {
      throw 'Lỗi hủy đơn hàng: $e';
    }
  }

  // Get all orders (for admin)
  Stream<List<model.Order>> getAllOrders() {
    return _firestore
        .collection(_collection)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => model.Order.fromFirestore(doc))
            .toList());
  }

  // Get orders by status
  Stream<List<model.Order>> getOrdersByStatus(String status) {
    return _firestore
        .collection(_collection)
        .where('status', isEqualTo: status)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => model.Order.fromFirestore(doc))
            .toList());
  }

  // Get pending orders for customer
  Stream<List<model.Order>> getPendingOrdersByCustomer(String customerId) {
    return _firestore
        .collection(_collection)
        .where('customerId', isEqualTo: customerId)
        .where('status', whereIn: ['pending', 'confirmed', 'processing', 'shipped'])
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => model.Order.fromFirestore(doc))
            .toList());
  }

  // Get completed orders for customer
  Stream<List<model.Order>> getCompletedOrdersByCustomer(String customerId) {
    return _firestore
        .collection(_collection)
        .where('customerId', isEqualTo: customerId)
        .where('status', whereIn: ['delivered', 'cancelled'])
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => model.Order.fromFirestore(doc))
            .toList());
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

  // Delete order (for admin only)
  Future<void> deleteOrder(String orderId) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(orderId)
          .delete();
    } catch (e) {
      throw 'Lỗi xóa đơn hàng: $e';
    }
  }

  // Get order statistics for customer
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

      for (var doc in snapshot.docs) {
        model.Order order = model.Order.fromFirestore(doc);
        totalSpent += order.total;
        
        if (order.status == 'delivered') {
          completedOrders++;
        } else if (order.status != 'cancelled') {
          pendingOrders++;
        }
      }

      return {
        'totalOrders': totalOrders,
        'totalSpent': totalSpent,
        'completedOrders': completedOrders,
        'pendingOrders': pendingOrders,
      };
    } catch (e) {
      throw 'Lỗi lấy thống kê: $e';
    }
  }
}
