import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api.dart';

class AuthNotifier extends ChangeNotifier {
  User? user;
  bool isLoading = false;
  String? error;

  // Hồ sơ & Hạng thành viên
  String customDisplayName = 'Mai Thị Hà';
  String customEmail = '23T1020147@husc.edu.vn';
  String customAvatar =
      'https://scontent.fdad3-8.fna.fbcdn.net/v/t39.30808-6/840206587_1804328320578734_3490062392824018630_n.jpg?stp=dst-jpg_tt6&cstp=mx960x957&ctp=s960x957&_nc_cat=109&_nc_map=urlgen_bucketless&ccb=1-7&_nc_sid=6ee11a&_nc_ohc=K7lm7RkA_3UQ7kNvwGMUPzF&_nc_oc=AdqNaZzMKbUuwkMGLHP2j6x6a9yUnHsdi2HOifoA3zn1ujn5MCXU8Y7FpHAbR2d0DV8&_nc_zt=23&_nc_ht=scontent.fdad3-8.fna&_nc_gid=q1FcOtZqvLoUSpovN0zHAg&_nc_ss=7b3a8&oh=00_AQUY2U7jd64ILVdNEQXYGe8Yw2KXL2K6RAoKJizZa8ha3w&oe=6B120FA4';
  String memberTier = 'Thành viên Kim Cương 💎';
  String phone = '0905 123 456';

  // 4 trạng thái đơn hàng: Chờ xác nhận (2), Chờ lấy hàng (1), Đang giao (3), Đánh giá (0)
  var orderCounts = {
    'pending': 2,
    'pickup': 1,
    'shipping': 3,
    'review': 0,
  };

  // Dữ liệu Địa chỉ & Ngân hàng (Thêm / Sửa / Xóa)
  var addresses = [
    {
      'id': 'addr_1',
      'label': 'Nhà riêng',
      'detail': '77 Nguyễn Huệ, Phú Nhuận, TP. Huế',
    },
  ];

  var bankAccounts = [
    {
      'id': 'bank_1',
      'bankName': 'Vietcombank',
      'accountNumber': '**** **** **** 8899',
      'holder': 'MAI THI HA',
    },
  ];

  // Cấu hình hệ thống
  bool isDarkMode = false;
  String languageCode = 'vi';
  bool isNotificationEnabled = true;
  String pushToken = 'fcm_shopeasy_token_98a7bc';

  static const _localizedStrings = {
    'vi': {
      'settings': 'Cài đặt hệ thống',
      'dark_mode': 'Chế độ tối',
      'language': 'Ngôn ngữ',
      'logout': 'Đăng xuất',
      'my_orders': 'Đơn hàng của tôi',
      'view_history': 'Xem lịch sử >',
      'order_pending': 'Chờ xác nhận',
      'order_pickup': 'Chờ lấy hàng',
      'order_shipping': 'Đang giao',
      'order_review': 'Đánh giá',
      'account_security': 'Tài khoản & Bảo mật',
      'personal_info': 'Thông tin cá nhân',
      'address_book': 'Sổ địa chỉ nhận hàng',
      'bank_wallet': 'Tài khoản ngân hàng / Ví',
      'app_notif': 'Thông báo ứng dụng',
    },
    'en': {
      'settings': 'System Settings',
      'dark_mode': 'Dark Mode',
      'language': 'Language',
      'logout': 'Log out',
      'my_orders': 'My Orders',
      'view_history': 'Order history >',
      'order_pending': 'Pending',
      'order_pickup': 'To Ship',
      'order_shipping': 'Shipping',
      'order_review': 'To Rate',
      'account_security': 'Account & Security',
      'personal_info': 'Personal Information',
      'address_book': 'Shipping Addresses',
      'bank_wallet': 'Bank Accounts / Wallet',
      'app_notif': 'App Notifications',
    },
  };

  String tr(String key) {
    return _localizedStrings[languageCode]?[key] ?? key;
  }

  Future<bool> login(String u, String p) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      user = await ApiService.login(u, p);
      await initializeAccountDashboard();
    } catch (e) {
      error = errorMessage(e);
    }
    isLoading = false;
    notifyListeners();
    return user != null;
  }

  // Khởi tạo trang: Gửi Token -> Gọi API lấy hồ sơ & số lượng đơn hàng (2, 1, 3)
  Future<void> initializeAccountDashboard() async {
    if (user == null) return;
    isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        ApiService.getMe(),
        ApiService.getOrderStatusCounts(user!.id),
      ]);
      user = results[0] as User;
      final counts = results[1] as Map;
      orderCounts = {
        'pending': counts['pending'] ?? 2,
        'pickup': counts['pickup'] ?? 1,
        'shipping': counts['shipping'] ?? 3,
        'review': 0,
      };
    } catch (e) {
      error = errorMessage(e);
    }
    isLoading = false;
    notifyListeners();
  }

  // Cập nhật Avatar lên server
  Future<void> updateAvatar(String newUrl) async {
    if (user != null) {
      await ApiService.uploadAvatar(user!.id, newUrl);
    }
    customAvatar = newUrl;
    notifyListeners();
  }

  // Cập nhật Thông tin cá nhân lên Database
  Future<void> updateProfileInfo({
    required String fullName,
    required String email,
    required String newPhone,
  }) async {
    if (user != null) {
      await ApiService.updateUserDatabase(user!.id, {
        'fullName': fullName,
        'email': email,
        'phone': newPhone,
      });
    }
    customDisplayName = fullName;
    customEmail = email;
    phone = newPhone;
    notifyListeners();
  }

  // Quản lý Địa chỉ (Thêm / Sửa / Xóa)
  Future<void> saveAddress(Map<String, String> item) async {
    final idx = addresses.indexWhere((e) => e['id'] == item['id']);
    if (idx >= 0) {
      addresses[idx] = item;
    } else {
      addresses.add(item);
    }
    if (user != null) {
      await ApiService.updateUserDatabase(user!.id, {'addresses': addresses});
    }
    notifyListeners();
  }

  Future<void> deleteAddress(String id) async {
    addresses.removeWhere((e) => e['id'] == id);
    if (user != null) {
      await ApiService.updateUserDatabase(user!.id, {'addresses': addresses});
    }
    notifyListeners();
  }

  // Quản lý Ngân hàng (Thêm / Sửa / Xóa)
  Future<void> saveBankAccount(Map<String, String> item) async {
    final idx = bankAccounts.indexWhere((e) => e['id'] == item['id']);
    if (idx >= 0) {
      bankAccounts[idx] = item;
    } else {
      bankAccounts.add(item);
    }
    if (user != null) {
      await ApiService.updateUserDatabase(
          user!.id, {'bankAccounts': bankAccounts});
    }
    notifyListeners();
  }

  Future<void> deleteBankAccount(String id) async {
    bankAccounts.removeWhere((e) => e['id'] == id);
    if (user != null) {
      await ApiService.updateUserDatabase(
          user!.id, {'bankAccounts': bankAccounts});
    }
    notifyListeners();
  }

  // Cài đặt hệ thống: Chế độ tối, Ngôn ngữ, Thông báo
  void toggleDarkMode(bool value) {
    isDarkMode = value;
    notifyListeners();
  }

  void setLanguage(String code) {
    languageCode = code;
    notifyListeners();
  }

  Future<void> togglePushNotification(bool enabled) async {
    isNotificationEnabled = enabled;
    notifyListeners();
    if (user != null) {
      await ApiService.updatePushTokenSetting(
        user!.id,
        enabled,
        enabled ? pushToken : null,
      );
    }
  }

  // Đăng xuất: Gọi API hủy Token -> Xóa phiên máy khách
  Future<void> logout() async {
    await ApiService.revokeTokenAndLogout();
    user = null;
    error = null;
    notifyListeners();
  }
}