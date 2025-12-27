import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/customer.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<String?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String address,
    required String city,
    required String postalCode,
  }) async {
    try {
      // Create user in Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create customer document in Firestore
      Customer customer = Customer(
        customerId: userCredential.user!.uid,
        email: email,
        fullName: fullName,
        phoneNumber: phoneNumber,
        address: address,
        city: city,
        postalCode: postalCode,
        createdAt: DateTime.now(),
        isActive: true,
      );

      await _firestore
          .collection('customers')
          .doc(userCredential.user!.uid)
          .set(customer.toMap());

      return userCredential.user!.uid;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        throw 'Mật khẩu quá yếu.';
      } else if (e.code == 'email-already-in-use') {
        throw 'Email đã được sử dụng.';
      } else {
        throw 'Lỗi đăng ký: ${e.message}';
      }
    } catch (e) {
      throw 'Lỗi: $e';
    }
  }

  // Sign in with email and password
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user!.uid;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw 'Không tìm thấy tài khoản.';
      } else if (e.code == 'wrong-password') {
        throw 'Mật khẩu không đúng.';
      } else {
        throw 'Lỗi đăng nhập: ${e.message}';
      }
    } catch (e) {
      throw 'Lỗi: $e';
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw 'Lỗi đăng xuất: $e';
    }
  }

  // Get customer data
  Future<Customer?> getCustomerData(String customerId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('customers')
          .doc(customerId)
          .get();

      if (doc.exists) {
        return Customer.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw 'Lỗi lấy thông tin khách hàng: $e';
    }
  }

  // Update customer data
  Future<void> updateCustomer(Customer customer) async {
    try {
      await _firestore
          .collection('customers')
          .doc(customer.customerId)
          .update(customer.toMap());
    } catch (e) {
      throw 'Lỗi cập nhật thông tin: $e';
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw 'Không tìm thấy email này.';
      } else {
        throw 'Lỗi: ${e.message}';
      }
    } catch (e) {
      throw 'Lỗi: $e';
    }
  }

  // Tạo admin account nếu chưa tồn tại
  Future<void> createAdminAccountIfNotExists() async {
    try {
      const String adminEmail = 'admin@example.com';
      const String adminPassword = '123456';

      // Thử tạo account mới
      try {
        UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
          email: adminEmail,
          password: adminPassword,
        );

        // Tạo customer document
        Customer customer = Customer(
          customerId: userCredential.user!.uid,
          email: adminEmail,
          fullName: 'Admin User',
          phoneNumber: '0901234567',
          address: '123 Admin Street',
          city: 'Ho Chi Minh City',
          postalCode: '70000',
          createdAt: DateTime.now(),
          isActive: true,
        );

        await _firestore
            .collection('customers')
            .doc(userCredential.user!.uid)
            .set(customer.toMap());

        // Logout
        await _auth.signOut();

        print('✅ Admin account created: $adminEmail / $adminPassword');
      } on FirebaseAuthException catch (e) {
        if (e.code == 'email-already-in-use') {
          print('✅ Admin account already exists: $adminEmail');
        } else {
          print('❌ Lỗi tạo admin account: ${e.message}');
        }
      }
    } catch (e) {
      print('❌ Lỗi: $e');
    }
  }
}
