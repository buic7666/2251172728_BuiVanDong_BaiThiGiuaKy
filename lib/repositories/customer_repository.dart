import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer.dart';

class CustomerRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'customers';

  // 1. Thêm Customer (3 điểm)
  Future<String> addCustomer(Customer customer) async {
    try {
      // Sử dụng customerId làm document ID
      await _firestore
          .collection(_collection)
          .doc(customer.customerId)
          .set(customer.toMap());
      
      return customer.customerId;
    } catch (e) {
      throw 'Lỗi thêm customer: $e';
    }
  }

  // 2. Lấy Customer theo ID (2 điểm)
  Future<Customer?> getCustomerById(String customerId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(customerId)
          .get();

      if (doc.exists) {
        return Customer.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw 'Lỗi lấy customer: $e';
    }
  }

  // 3. Lấy tất cả Customers (2 điểm)
  Future<List<Customer>> getAllCustomers() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Customer.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Lỗi lấy danh sách customers: $e';
    }
  }

  // Stream version của getAllCustomers
  Stream<List<Customer>> getAllCustomersStream() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Customer.fromFirestore(doc))
            .toList());
  }

  // 4. Cập nhật Customer (3 điểm)
  Future<void> updateCustomer(Customer customer) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(customer.customerId)
          .update(customer.toMap());
    } catch (e) {
      throw 'Lỗi cập nhật customer: $e';
    }
  }

  // Update từng field cụ thể
  Future<void> updateCustomerFields(
    String customerId,
    Map<String, dynamic> fields,
  ) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(customerId)
          .update(fields);
    } catch (e) {
      throw 'Lỗi cập nhật thông tin: $e';
    }
  }

  // 5. Xóa Customer (2 điểm) - Kiểm tra có đơn hàng đang xử lý không
  Future<void> deleteCustomer(String customerId) async {
    try {
      // Kiểm tra có đơn hàng đang xử lý không
      QuerySnapshot orderSnapshot = await _firestore
          .collection('orders')
          .where('customerId', isEqualTo: customerId)
          .where('status', whereIn: ['pending', 'confirmed', 'processing', 'shipped'])
          .get();

      if (orderSnapshot.docs.isNotEmpty) {
        throw 'Không thể xóa customer vì còn ${orderSnapshot.docs.length} đơn hàng đang xử lý';
      }

      // Nếu không có đơn hàng đang xử lý, cho phép xóa
      await _firestore
          .collection(_collection)
          .doc(customerId)
          .delete();
    } catch (e) {
      throw 'Lỗi xóa customer: $e';
    }
  }

  // Deactivate customer thay vì xóa (soft delete)
  Future<void> deactivateCustomer(String customerId) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(customerId)
          .update({'isActive': false});
    } catch (e) {
      throw 'Lỗi vô hiệu hóa customer: $e';
    }
  }

  // Activate customer
  Future<void> activateCustomer(String customerId) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(customerId)
          .update({'isActive': true});
    } catch (e) {
      throw 'Lỗi kích hoạt customer: $e';
    }
  }

  // Lấy customers theo trạng thái
  Future<List<Customer>> getCustomersByStatus(bool isActive) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('isActive', isEqualTo: isActive)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Customer.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Lỗi lấy customers theo trạng thái: $e';
    }
  }

  // Tìm kiếm customers theo email hoặc tên
  Future<List<Customer>> searchCustomers(String query) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .get();

      return snapshot.docs
          .map((doc) => Customer.fromFirestore(doc))
          .where((customer) =>
              customer.fullName.toLowerCase().contains(query.toLowerCase()) ||
              customer.email.toLowerCase().contains(query.toLowerCase()) ||
              customer.phoneNumber.contains(query))
          .toList();
    } catch (e) {
      throw 'Lỗi tìm kiếm customers: $e';
    }
  }

  // Kiểm tra email đã tồn tại chưa
  Future<bool> isEmailExists(String email) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw 'Lỗi kiểm tra email: $e';
    }
  }

  // Lấy thống kê customer
  Future<Map<String, dynamic>> getCustomerStats(String customerId) async {
    try {
      // Lấy tổng số đơn hàng
      QuerySnapshot ordersSnapshot = await _firestore
          .collection('orders')
          .where('customerId', isEqualTo: customerId)
          .get();

      int totalOrders = ordersSnapshot.docs.length;
      double totalSpent = 0;
      int completedOrders = 0;

      for (var doc in ordersSnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        totalSpent += (data['total'] ?? 0).toDouble();
        if (data['status'] == 'delivered') {
          completedOrders++;
        }
      }

      return {
        'totalOrders': totalOrders,
        'totalSpent': totalSpent,
        'completedOrders': completedOrders,
        'pendingOrders': totalOrders - completedOrders,
      };
    } catch (e) {
      throw 'Lỗi lấy thống kê: $e';
    }
  }
}
