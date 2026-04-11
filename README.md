# 📔 Ứng Dụng Nhật Ký Cá Nhân

Ứng dụng ghi lại kỷ niệm cá nhân dạng nhật ký xây dựng bằng Flutter.

## Tính năng

- ✅ Thêm, xem, sửa, xoá nhật ký
- ✅ 6 trường thông tin: Tiêu đề, Thời gian, Hình ảnh, Nội dung, Nhắc lại, Hình thức nhắc
- ✅ Tìm kiếm nhật ký theo tiêu đề hoặc nội dung
- ✅ Chọn hình ảnh từ camera hoặc thư viện ảnh
- ✅ Nhắc nhở kỷ niệm: sau 3 tháng / 1 năm / 10 năm
- ✅ Hình thức nhắc: Chuông, Email, Thông báo
- ✅ Lưu dữ liệu cục bộ bằng SQLite (sqflite)
- ✅ Giao diện đẹp, thân thiện, responsive

## Cài đặt và chạy

### Yêu cầu
- Flutter SDK >= 3.0.0
- Android Studio hoặc VS Code có Flutter extension
- Thiết bị Android hoặc Emulator

### Bước 1: Cài thư viện
```bash
flutter pub get
```

### Bước 2: Chạy ứng dụng
```bash
flutter run
```
Hoặc nhấn nút Run ▶️ trong Android Studio

## Cấu trúc thư mục

```
lib/
├── main.dart                    # Điểm khởi động app
├── models/
│   └── diary_entry.dart         # Model dữ liệu nhật ký
├── services/
│   ├── database_service.dart    # Quản lý SQLite
│   └── notification_service.dart # Quản lý thông báo
└── screens/
    ├── home_screen.dart          # Màn hình danh sách
    ├── add_edit_screen.dart      # Màn hình thêm/sửa
    └── detail_screen.dart        # Màn hình chi tiết
```

## Công nghệ sử dụng
- **sqflite**: Lưu trữ dữ liệu cục bộ
- **image_picker**: Chọn ảnh từ camera/thư viện
- **flutter_local_notifications**: Thông báo nhắc nhở
- **intl**: Định dạng ngày tháng tiếng Việt
