import 'package:flutter/material.dart';
import '../services/data_seeder.dart';

class AdminSeederScreen extends StatefulWidget {
  const AdminSeederScreen({super.key});

  @override
  State<AdminSeederScreen> createState() => _AdminSeederScreenState();
}

class _AdminSeederScreenState extends State<AdminSeederScreen> {
  final DataSeeder _seeder = DataSeeder();
  bool _isLoading = false;
  String _message = '';

  Future<void> _seedProducts() async {
    setState(() {
      _isLoading = true;
      _message = 'Đang thêm sản phẩm...';
    });

    try {
      await _seeder.seedProducts();
      setState(() {
        _message = '✅ Đã thêm thành công 10 sản phẩm!';
        _isLoading = false;
      });
      
      // Show success dialog
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Thành công!'),
            content: const Text('Đã thêm 10 sản phẩm mẫu vào Firestore.\n\nBạn có thể quay lại trang chủ để xem sản phẩm.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop(); // Quay về màn hình trước
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() {
        _message = '❌ Lỗi: $e';
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _clearProducts() async {
    // Confirm dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận'),
        content: const Text('Bạn có chắc muốn xóa TẤT CẢ sản phẩm?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isLoading = true;
      _message = 'Đang xóa sản phẩm...';
    });

    try {
      await _seeder.clearProducts();
      setState(() {
        _message = '✅ Đã xóa tất cả sản phẩm!';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _message = '❌ Lỗi: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _resetAndSeed() async {
    // Confirm dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận'),
        content: const Text('Xóa tất cả sản phẩm cũ và thêm 10 sản phẩm mới?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Đồng ý'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isLoading = true;
      _message = 'Đang reset dữ liệu...';
    });

    try {
      await _seeder.resetAndSeed();
      setState(() {
        _message = '✅ Đã reset và thêm lại sản phẩm!';
        _isLoading = false;
      });
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Thành công!'),
            content: const Text('Đã reset và thêm lại 10 sản phẩm mẫu.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() {
        _message = '❌ Lỗi: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - Seed Data'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.admin_panel_settings,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            const Text(
              'Quản Lý Dữ Liệu Firestore',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Thêm hoặc xóa dữ liệu sản phẩm mẫu',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Seed Products Button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _seedProducts,
              icon: const Icon(Icons.add_circle),
              label: const Text('Thêm 10 Sản Phẩm Mẫu'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            // Reset and Seed Button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _resetAndSeed,
              icon: const Icon(Icons.refresh),
              label: const Text('Xóa & Thêm Lại'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            // Clear Products Button
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _clearProducts,
              icon: const Icon(Icons.delete_forever),
              label: const Text('Xóa Tất Cả Sản Phẩm'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                foregroundColor: Colors.red,
              ),
            ),
            const SizedBox(height: 32),

            // Status message
            if (_message.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _message,
                  style: const TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),

            // Loading indicator
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),

            const Spacer(),

            // Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '📝 Lưu ý:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '• Thêm 10 sản phẩm: iPhone, Samsung, MacBook, iPad, AirPods, Áo, Quần, Sách, LEGO',
                    style: TextStyle(fontSize: 12),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '• Xóa & Thêm lại: Xóa hết dữ liệu cũ trước khi thêm mới',
                    style: TextStyle(fontSize: 12),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '• Chỉ dùng cho môi trường development/testing',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
