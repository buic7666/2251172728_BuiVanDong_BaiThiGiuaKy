import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../repositories/order_repository.dart';
import '../models/order.dart' as model;

class OrderDetailScreen extends StatefulWidget {
  final model.Order order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final OrderRepository _orderRepository = OrderRepository();
  late model.Order _currentOrder;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _currentOrder = widget.order;
    _loadLatestOrderData();
  }

  // Tải dữ liệu mới nhất của đơn hàng để đảm bảo trạng thái hiển thị đúng
  Future<void> _loadLatestOrderData() async {
    try {
      final latest = await _orderRepository.getOrderById(_currentOrder.orderId);
      if (latest != null && mounted) {
        setState(() => _currentOrder = latest);
      }
    } catch (e) {
      debugPrint('Lỗi tải dữ liệu đơn hàng: $e');
    }
  }

  // Xử lý hủy đơn hàng
  Future<void> _cancelOrder() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận hủy đơn'),
        content: const Text('Bạn có chắc muốn hủy đơn hàng này? Stock sẽ được hoàn lại.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Không'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hủy đơn', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      await _orderRepository.updateOrderStatus(_currentOrder.orderId, 'cancelled');
      await _loadLatestOrderData(); // Tải lại để cập nhật giao diện
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã hủy đơn hàng thành công'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Đơn hàng #${_currentOrder.orderId.substring(0, 8)}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusCard(),
            const SizedBox(height: 16),
            const Text(
              'Danh sách sản phẩm:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // Sử dụng spread operator (...) để render danh sách items
            if (_currentOrder.items.isNotEmpty)
              ..._currentOrder.items.map(_buildItemCard)
            else
              const Text("Không có sản phẩm nào"),
            const SizedBox(height: 16),
            _buildSummaryCard(),
            const SizedBox(height: 16),
            _buildShippingPaymentCard(),
            const SizedBox(height: 24),
            // Chỉ hiện nút hủy nếu trạng thái là 'pending'
            if (_currentOrder.status == 'pending')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _cancelOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Hủy Đơn Hàng',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Widget hiển thị trạng thái đơn hàng
  Widget _buildStatusCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Trạng thái:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(_currentOrder.status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    // Giả sử model có hàm getStatusText, nếu không bạn dùng hàm _getStatusText bên dưới
                    _getStatusText(_currentOrder.status), 
                    style: TextStyle(
                      color: _getStatusColor(_currentOrder.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Ngày đặt: ${DateFormat('dd/MM/yyyy HH:mm').format(_currentOrder.orderDate)}',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  // Widget hiển thị từng sản phẩm
  Widget _buildItemCard(model.OrderItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.productName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text('Số lượng: ${item.quantity}', style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 4),
                  Text(
                    'Giá: ${NumberFormat('#,###').format(item.price)} ₫',
                    style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text('Thành tiền:'),
                Text(
                  '${NumberFormat('#,###').format(item.subtotal)} ₫',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Widget tổng kết tiền
  Widget _buildSummaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tạm tính:'),
                Text('${NumberFormat('#,###').format(_currentOrder.subtotal)} ₫'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Phí vận chuyển:'),
                Text('${NumberFormat('#,###').format(_currentOrder.shippingFee)} ₫'),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tổng cộng:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(
                  '${NumberFormat('#,###').format(_currentOrder.total)} ₫',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Widget thông tin giao hàng và thanh toán
  Widget _buildShippingPaymentCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Thông tin giao hàng:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            Text(_currentOrder.shippingAddress, style: TextStyle(color: Colors.grey[700])),
            const SizedBox(height: 16),
            const Text('Phương thức thanh toán:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            Text(_getPaymentMethodText(_currentOrder.paymentMethod), style: TextStyle(color: Colors.grey[700])),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  _currentOrder.paymentStatus == 'paid' ? Icons.check_circle : Icons.hourglass_bottom,
                  color: _currentOrder.paymentStatus == 'paid' ? Colors.green : Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Thanh toán: ${_getPaymentStatusText(_currentOrder.paymentStatus)}',
                  style: TextStyle(
                    color: _currentOrder.paymentStatus == 'paid' ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- Các hàm tiện ích (Helpers) ---

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'confirmed': return Colors.blue;
      case 'processing': return Colors.purple;
      case 'shipped': return Colors.teal;
      case 'delivered': return Colors.green;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    // Nếu trong Model Order của bạn chưa có hàm getStatusText() thì dùng hàm này
    switch (status) {
      case 'pending': return 'Chờ xử lý';
      case 'confirmed': return 'Đã xác nhận';
      case 'processing': return 'Đang xử lý';
      case 'shipped': return 'Đang giao';
      case 'delivered': return 'Đã giao hàng';
      case 'cancelled': return 'Đã hủy';
      default: return status;
    }
  }

  String _getPaymentMethodText(String method) {
    switch (method) {
      case 'cash': return 'Tiền mặt khi nhận hàng';
      case 'card': return 'Thẻ tín dụng/ghi nợ';
      case 'bank_transfer': return 'Chuyển khoản ngân hàng';
      default: return method;
    }
  }

  String _getPaymentStatusText(String status) {
    switch (status) {
      case 'pending': return 'Chờ thanh toán';
      case 'paid': return 'Đã thanh toán';
      case 'failed': return 'Thanh toán thất bại';
      default: return status;
    }
  }
}