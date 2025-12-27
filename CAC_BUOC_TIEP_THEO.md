# ✅ HƯỚNG DẪN THIẾT LẬP FIRESTORE VÀ AUTHENTICATION

Firebase đã được kết nối thành công! Bây giờ cần hoàn thành các bước sau:

## 📝 BƯỚC 1: BẬT AUTHENTICATION

1. Vào Firebase Console: https://console.firebase.google.com/project/baithigiuaky-21f3c/authentication
2. Click "Get started"
3. Chọn "Email/Password"
4. Bật "Enable" 
5. Click "Save"

## 📝 BƯỚC 2: TẠO FIRESTORE COLLECTIONS

### Collection 1: products (Sản phẩm mẫu)

1. Vào Firestore Database: https://console.firebase.google.com/project/baithigiuaky-21f3c/firestore
2. Click "+ Start collection"
3. Collection ID: `products`
4. Click "Next"

#### Thêm 5 sản phẩm mẫu:

**Sản phẩm 1:**
```
Document ID: (Auto-ID)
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
- createdAt (timestamp): [Click "Use timestamp"]
```

**Sản phẩm 2:**
```
Document ID: (Auto-ID)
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
- createdAt (timestamp): [Click "Use timestamp"]
```

**Sản phẩm 3:**
```
Document ID: (Auto-ID)
Fields:
- name (string): "MacBook Pro 16 M3"
- description (string): "Laptop chuyên nghiệp cho developer"
- price (number): 65990000
- category (string): "Electronics"
- brand (string): "Apple"
- stock (number): 20
- imageUrl (string): "https://cdn.tgdd.vn/Products/Images/44/309016/macbook-pro-16-inch-m3-pro-2023-black-thumb-600x600.jpg"
- rating (number): 4.9
- reviewCount (number): 567
- isAvailable (boolean): true
- createdAt (timestamp): [Click "Use timestamp"]
```

**Sản phẩm 4:**
```
Document ID: (Auto-ID)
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
- createdAt (timestamp): [Click "Use timestamp"]
```

**Sản phẩm 5:**
```
Document ID: (Auto-ID)
Fields:
- name (string): "Sách: Sapiens"
- description (string): "Bestseller về lịch sử nhân loại"
- price (number): 189000
- category (string): "Books"
- brand (string): "NXB Trẻ"
- stock (number): 75
- imageUrl (string): "https://salt.tikicdn.com/cache/750x750/ts/product/ee/90/e1/dfe6b0bddef5c72bc14c40a0609e5a2c.jpg"
- rating (number): 4.9
- reviewCount (number): 4521
- isAvailable (boolean): true
- createdAt (timestamp): [Click "Use timestamp"]
```

### Collection 2 & 3 sẽ tự động tạo:
- `customers` - Tự động tạo khi user đăng ký
- `orders` - Tự động tạo khi user đặt hàng

## 📝 BƯỚC 3: CẬP NHẬT FIRESTORE RULES

1. Vào Firestore > Rules
2. Thay thế nội dung bằng:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Customers
    match /customers/{customerId} {
      allow read, write: if request.auth != null && request.auth.uid == customerId;
    }
    
    // Products - tất cả user đã login có thể đọc
    match /products/{productId} {
      allow read: if request.auth != null;
      allow write: false;
    }
    
    // Orders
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

3. Click "Publish"

## 🚀 BƯỚC 4: CHẠY ỨNG DỤNG

```bash
cd D:\Hoc_Nam4\Laptrinhadroid\baithigiuakyfirebase
flutter run
```

## ✅ KIỂM TRA

1. Mở app → Đăng ký tài khoản mới
2. Xem danh sách sản phẩm
3. Thêm vào giỏ hàng
4. Đặt hàng
5. Xem đơn hàng

## 🔗 LINKS NHANH

- Firebase Console: https://console.firebase.google.com/project/baithigiuaky-21f3c
- Authentication: https://console.firebase.google.com/project/baithigiuaky-21f3c/authentication
- Firestore: https://console.firebase.google.com/project/baithigiuaky-21f3c/firestore
- Project Settings: https://console.firebase.google.com/project/baithigiuaky-21f3c/settings/general

---

**Firebase đã kết nối thành công!** 🎉

File `firebase_options.dart` đã được tạo tự động với thông tin:
- Project ID: baithigiuaky-21f3c
- Android App ID: 1:977267296904:android:028753b0d10f4fe079ad3d
- iOS App ID: 1:977267296904:ios:399d417a683d723379ad3d
- Web App ID: 1:977267296904:web:c94b33929578654a79ad3d

Bây giờ chỉ cần bật Authentication và thêm dữ liệu sản phẩm là có thể chạy app!
