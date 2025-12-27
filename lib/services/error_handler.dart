// Real-time Error Handling Service (Phần 5: 10 điểm)

import 'package:flutter/material.dart';

class ErrorHandler {
  // 1. Real-time Updates (5 điểm) - Hỗ trợ StreamBuilder và Real-time Error Handling
  
  static Future<void> handleError(
    BuildContext context,
    dynamic error,
  ) async {
    String message = _getErrorMessage(error);
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Đóng',
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
    }
  }

  // 2. Error Handling (5 điểm) - Xử lý các lỗi phổ biến
  
  static String _getErrorMessage(dynamic error) {
    String errorString = error.toString();

    // Lỗi hết hàng
    if (errorString.contains('Không đủ hàng')) {
      return '❌ Sản phẩm không đủ số lượng yêu cầu';
    }
    if (errorString.contains('chỉ còn')) {
      return '❌ Không đủ hàng trong kho';
    }

    // Lỗi đơn hàng không tồn tại
    if (errorString.contains('Không tìm thấy đơn hàng')) {
      return '❌ Đơn hàng không tồn tại';
    }

    // Lỗi khôi phục stock
    if (errorString.contains('Lỗi hoàn lại stock') || 
        errorString.contains('Lỗi tăng kho')) {
      return '⚠️ Có lỗi khi xử lý kho hàng, vui lòng liên hệ support';
    }

    // Lỗi validation
    if (errorString.contains('Tổng tiền không khớp')) {
      return '❌ Tổng tiền không chính xác';
    }
    if (errorString.contains('Tổng cộng không khớp')) {
      return '❌ Tổng cộng không chính xác';
    }

    // Lỗi không thể hủy
    if (errorString.contains('Không thể hủy đơn hàng đã giao')) {
      return '❌ Không thể hủy đơn hàng đã giao';
    }
    if (errorString.contains('Không thể hủy')) {
      return '❌ Không thể hủy đơn hàng này';
    }

    // Lỗi customer còn đơn hàng đang xử lý
    if (errorString.contains('đơn hàng đang xử lý')) {
      return '❌ Không thể xóa vì còn đơn hàng đang xử lý';
    }

    // Lỗi tìm kiếm
    if (errorString.contains('Lỗi tìm kiếm')) {
      return '❌ Lỗi khi tìm kiếm sản phẩm';
    }

    // Lỗi lọc
    if (errorString.contains('Lỗi lọc')) {
      return '❌ Lỗi khi lọc sản phẩm';
    }

    // Lỗi firebase
    if (errorString.contains('permission-denied')) {
      return '❌ Bạn không có quyền thực hiện hành động này';
    }
    if (errorString.contains('unavailable')) {
      return '❌ Dịch vụ tạm thời không có sẵn, vui lòng thử lại';
    }
    if (errorString.contains('network')) {
      return '❌ Lỗi kết nối mạng, vui lòng kiểm tra internet';
    }

    // Lỗi authentication
    if (errorString.contains('email-already-in-use')) {
      return '❌ Email đã được sử dụng';
    }
    if (errorString.contains('weak-password')) {
      return '❌ Mật khẩu quá yếu (tối thiểu 6 ký tự)';
    }
    if (errorString.contains('user-not-found')) {
      return '❌ Tài khoản không tồn tại';
    }
    if (errorString.contains('wrong-password')) {
      return '❌ Mật khẩu không đúng';
    }

    // Lỗi mặc định
    return '❌ Lỗi: $errorString';
  }

  // Real-time error untuk StreamBuilder
  static Widget buildErrorWidget(Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 8),
          Text(
            _getErrorMessage(error),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  // Loading widget
  static Widget buildLoadingWidget() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  // Empty widget
  static Widget buildEmptyWidget(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.info_outline,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  // Validation helpers
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập email';
    }
    if (!value.contains('@')) {
      return 'Email không hợp lệ';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập mật khẩu';
    }
    if (value.length < 6) {
      return 'Mật khẩu phải có ít nhất 6 ký tự';
    }
    return null;
  }

  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập số điện thoại';
    }
    if (value.length < 10) {
      return 'Số điện thoại không hợp lệ';
    }
    return null;
  }

  static String? validateAddress(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập địa chỉ';
    }
    if (value.length < 5) {
      return 'Địa chỉ quá ngắn';
    }
    return null;
  }

  static String? validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập họ tên';
    }
    if (value.length < 3) {
      return 'Họ tên quá ngắn';
    }
    return null;
  }

  // Check stock availability
  static String? validateStock(int availableStock, int requestedQuantity) {
    if (availableStock <= 0) {
      return 'Sản phẩm đã hết hàng';
    }
    if (requestedQuantity > availableStock) {
      return 'Chỉ còn $availableStock sản phẩm trong kho';
    }
    return null;
  }

  // Check order can be cancelled
  static String? validateOrderCancellation(String status) {
    if (status == 'delivered') {
      return 'Không thể hủy đơn hàng đã giao';
    }
    if (status == 'cancelled') {
      return 'Đơn hàng đã bị hủy';
    }
    if (status == 'shipped') {
      return 'Không thể hủy đơn hàng đang giao';
    }
    return null;
  }
}
