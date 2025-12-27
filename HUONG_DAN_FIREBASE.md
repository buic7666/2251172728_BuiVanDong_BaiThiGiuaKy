# Hướng Dẫn Thiết Lập Firebase

## 🔥 Thiết Lập Firebase Project

### Bước 1: Tạo Firebase Project
1. Truy cập [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" hoặc "Thêm dự án"
3. Nhập tên project: `cuahang-online` (hoặc tên bạn muốn)
4. Tắt Google Analytics (không bắt buộc cho project này)
5. Click "Create project"

### Bước 2: Thêm App vào Firebase Project

#### Cho Android:
1. Click icon Android trong Firebase Console
2. Nhập package name: `com.example.baithigiuakyfirebase`
3. Nhập app nickname: `CuaHangOnline`
4. Click "Register app"
5. Download file `google-services.json`
6. Copy file vào `android/app/`

#### Cho iOS (optional):
1. Click icon iOS trong Firebase Console
2. Nhập bundle ID: `com.example.baithigiuakyfirebase`
3. Download file `GoogleService-Info.plist`
4. Copy vào `ios/Runner/`

### Bước 3: Cài Đặt Firebase CLI

```bash
# Cài Firebase CLI
npm install -g firebase-tools

# Cài FlutterFire CLI
dart pub global activate flutterfire_cli

# Đăng nhập Firebase
firebase login

# Cấu hình Firebase cho Flutter
flutterfire configure
```

Khi chạy `flutterfire configure`:
- Chọn project vừa tạo
- Chọn platforms (Android, iOS, Web)
- File `firebase_options.dart` sẽ được tạo tự động

### Bước 4: Bật Firebase Authentication

1. Vào Firebase Console > Authentication
2. Click "Get started"
3. Chọn tab "Sign-in method"
4. Click "Email/Password"
5. Bật "Enable"
6. Click "Save"

### Bước 5: Tạo Firestore Database

1. Vào Firebase Console > Firestore Database
2. Click "Create database"
3. Chọn "Start in test mode" (cho development)
4. Chọn location gần nhất (ví dụ: asia-southeast1)
5. Click "Enable"

### Bước 6: Tạo Collections và Thêm Dữ Liệu Mẫu

#### Collection: products

Click "Start collection" → Nhập tên: `products`

**Sản phẩm mẫu 1:**
```
Document ID: (auto-generate)

Fields:
- name (string): "iPhone 15 Pro Max"
- description (string): "Smartphone cao cấp với chip A17 Pro"
- price (number): 29990000
- category (string): "Electronics"
- brand (string): "Apple"
- stock (number): 50
- imageUrl (string): "https://cdn.tgdd.vn/Products/Images/42/305658/iphone-15-pro-max-blue-thumbnew-600x600.jpg"
- rating (number): 4.8
- reviewCount (number): 1250
- isAvailable (boolean): true
- createdAt (timestamp): [Click "Set to current time"]
```

**Sản phẩm mẫu 2:**
```
Document ID: (auto-generate)

Fields:
- name (string): "Samsung Galaxy S24 Ultra"
- description (string): "Flagship Android với bút S Pen"
- price (number): 28990000
- category (string): "Electronics"
- brand (string): "Samsung"
- stock (number): 35
- imageUrl (string): "https://cdn.tgdd.vn/Products/Images/42/307174/samsung-galaxy-s24-ultra-grey-thumbnew-600x600.jpg"
- rating (number): 4.7
- reviewCount (number): 980
- isAvailable (boolean): true
- createdAt (timestamp): [Click "Set to current time"]
```

**Sản phẩm mẫu 3:**
```
Document ID: (auto-generate)

Fields:
- name (string): "MacBook Pro 16 inch M3"
- description (string): "Laptop chuyên nghiệp cho developer"
- price (number): 65990000
- category (string): "Electronics"
- brand (string): "Apple"
- stock (number): 20
- imageUrl (string): "https://cdn.tgdd.vn/Products/Images/44/309016/macbook-pro-16-inch-m3-pro-2023-black-thumb-600x600.jpg"
- rating (number): 4.9
- reviewCount (number): 567
- isAvailable (boolean): true
- createdAt (timestamp): [Click "Set to current time"]
```

**Sản phẩm mẫu 4:**
```
Document ID: (auto-generate)

Fields:
- name (string): "Áo thun nam basic"
- description (string): "Áo thun cotton 100% thoáng mát"
- price (number): 199000
- category (string): "Clothing"
- brand (string): "Local Brand"
- stock (number): 100
- imageUrl (string): "https://salt.tikicdn.com/cache/750x750/ts/product/ca/28/db/49e4b5f888e885cc92ea303c7fa5e9a0.jpg"
- rating (number): 4.5
- reviewCount (number): 2340
- isAvailable (boolean): true
- createdAt (timestamp): [Click "Set to current time"]
```

**Sản phẩm mẫu 5:**
```
Document ID: (auto-generate)

Fields:
- name (string): "Sách: Sapiens - Lược Sử Loài Người"
- description (string): "Bestseller về lịch sử nhân loại"
- price (number): 189000
- category (string): "Books"
- brand (string): "NXB Trẻ"
- stock (number): 75
- imageUrl (string): "https://salt.tikicdn.com/cache/750x750/ts/product/ee/90/e1/dfe6b0bddef5c72bc14c40a0609e5a2c.jpg"
- rating (number): 4.9
- reviewCount (number): 4521
- isAvailable (boolean): true
- createdAt (timestamp): [Click "Set to current time"]
```

### Bước 7: Cập nhật Firestore Rules (Production)

Vào Firestore > Rules và thay thế bằng:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Customers - chỉ user tự quản lý dữ liệu của mình
    match /customers/{customerId} {
      allow read, write: if request.auth != null && request.auth.uid == customerId;
    }
    
    // Products - mọi user đã đăng nhập đều đọc được
    match /products/{productId} {
      allow read: if request.auth != null;
      allow write: false; // Chỉ admin mới write (cần implement admin role)
    }
    
    // Orders - chỉ user tự quản lý đơn hàng của mình
    match /orders/{orderId} {
      allow read: if request.auth != null && 
                     resource.data.customerId == request.auth.uid;
      allow create: if request.auth != null && 
                       request.resource.data.customerId == request.auth.uid;
      allow update, delete: if request.auth != null && 
                               resource.data.customerId == request.auth.uid;
    }
  }
}
```

Click "Publish"

## ✅ Kiểm Tra Cấu Hình

### 1. Kiểm tra file firebase_options.dart
File này phải có các thông tin:
- apiKey
- appId
- messagingSenderId
- projectId
- storageBucket

### 2. Kiểm tra dependencies trong pubspec.yaml
```yaml
dependencies:
  firebase_core: ^3.8.1
  firebase_auth: ^5.3.3
  cloud_firestore: ^5.5.1
  provider: ^6.1.2
  intl: ^0.20.1
```

### 3. Chạy lệnh
```bash
flutter pub get
flutter run
```

## 🎯 Test Ứng Dụng

1. **Đăng ký tài khoản mới:**
   - Mở app → Click "Đăng ký ngay"
   - Điền đầy đủ thông tin
   - Click "Đăng ký"

2. **Kiểm tra Firebase Console:**
   - Authentication > Users: Kiểm tra user vừa đăng ký
   - Firestore > customers: Kiểm tra document customer

3. **Xem sản phẩm:**
   - Trang chủ hiển thị danh sách sản phẩm
   - Lọc theo category
   - Xem chi tiết sản phẩm

4. **Thêm vào giỏ và đặt hàng:**
   - Thêm sản phẩm vào giỏ
   - Vào giỏ hàng → Đặt hàng
   - Kiểm tra Firestore > orders

5. **Theo dõi đơn hàng:**
   - Tab "Đơn hàng" để xem lịch sử
   - Click vào đơn để xem chi tiết
   - Thử hủy đơn hàng

## 🔧 Troubleshooting

### Lỗi "No Firebase App '[DEFAULT]' has been created"
- Đảm bảo đã gọi `Firebase.initializeApp()` trong main()
- Kiểm tra file `firebase_options.dart` tồn tại

### Lỗi "PERMISSION_DENIED"
- Kiểm tra Firestore Rules
- Đảm bảo user đã đăng nhập

### Lỗi khi build Android
- Kiểm tra file `google-services.json` trong `android/app/`
- Kiểm tra `android/build.gradle` có plugin google-services

### Không hiển thị sản phẩm
- Kiểm tra Firestore đã có collection `products`
- Kiểm tra field `isAvailable` = true
- Kiểm tra Firebase Rules cho phép read

## 📱 Chạy Trên Thiết Bị Thực

### Android:
```bash
flutter run --release
```

### iOS:
```bash
flutter run --release
```

## 🎉 Hoàn Thành!

Ứng dụng của bạn đã sẵn sàng sử dụng với Firebase!
