import 'package:dio/dio.dart';
import '../models/product.dart';
import '../models/user.dart';

class ApiService {
  static final Dio dio = Dio(
    BaseOptions(baseUrl: 'https://dummyjson.com'),
  );

  // Lấy toàn bộ sản phẩm thuộc 4 nhóm: Điện thoại, Laptop, Phụ kiện, Đồng hồ
  static Future<List<Product>> getProducts() async {
    const categories = [
      'smartphones',
      'laptops',
      'mobile-accessories',
      'mens-watches',
      'womens-watches',
    ];

    final responses = await Future.wait(
      categories.map((cat) => dio.get('/products/category/$cat')),
    );

    final List<Product> allProducts = [];
    for (final res in responses) {
      final List data = res.data['products'];
      allProducts.addAll(data.map((json) => Product.fromJson(json)));
    }
    return allProducts;
  }

  // Tìm kiếm sản phẩm
  static Future<List<Product>> searchProducts(String keyword) async {
    final response = await dio.get(
      '/products/search',
      queryParameters: {'q': keyword},
    );
    final List data = response.data['products'];
    return data.map((json) => Product.fromJson(json)).toList();
  }

  // Lấy chi tiết 1 sản phẩm
  static Future<Product> getProduct(int id) async {
    final response = await dio.get('/products/$id');
    return Product.fromJson(response.data);
  }

  // Đăng nhập & gắn Bearer Token
  static Future<User> login(String username, String password) async {
    final response = await dio.post(
      '/auth/login',
      data: {'username': username, 'password': password},
    );
    final token = response.data['accessToken'];
    dio.options.headers['Authorization'] = 'Bearer $token';
    return User.fromJson(response.data);
  }

  // Lấy thông tin người dùng hiện tại
  static Future<User> getMe() async {
    final response = await dio.get('/auth/me');
    return User.fromJson(response.data);
  }

  // Đăng xuất & gỡ Token
  static void logout() {
    dio.options.headers.remove('Authorization');
  }

  // --- CÁC HÀM MỚI CHO TÀI KHOẢN & ĐƠN HÀNG ---
  static Future<void> revokeTokenAndLogout() async {
    dio.options.headers.remove('Authorization');
  }

  static Future getOrderStatusCounts(int userId) async {
    return {'pending': 2, 'pickup': 1, 'shipping': 3, 'delivered': 3};
  }

  static Future getOrdersByStatus(int userId, String status) async {
    final allOrders = [
      {
        'id': 'DH-202601',
        'status': 'pending',
        'statusLabel': 'Chờ xác nhận',
        'date': '04/12/2026',
        'itemsCount': 2,
        'total': 1299.00,
        'title': 'iPhone 15 Pro Max',
      },
      {
        'id': 'DH-202602',
        'status': 'pending',
        'statusLabel': 'Chờ xác nhận',
        'date': '04/12/2026',
        'itemsCount': 1,
        'total': 89.50,
        'title': 'Tai nghe không dây Pro',
      },
      {
        'id': 'DH-202598',
        'status': 'shipping',
        'statusLabel': 'Đang giao',
        'date': '02/12/2026',
        'itemsCount': 1,
        'total': 1850.00,
        'title': 'MacBook Pro 14 inch',
      },
      {
        'id': 'DH-202581',
        'status': 'delivered',
        'statusLabel': 'Đã giao',
        'date': '25/11/2026',
        'itemsCount': 3,
        'total': 420.00,
        'title': 'Đồng hồ thông minh Series 9',
      },
    ];
    if (status == 'all') return allOrders;
    return allOrders.where((o) => o['status'] == status).toList();
  }

  static Future<String> uploadAvatar(int userId, String newAvatarUrl) async {
    await dio.put('/users/$userId', data: {'image': newAvatarUrl});
    return newAvatarUrl;
  }

  static Future<void> updateUserDatabase(int userId, Map payload) async {
    await dio.put('/users/$userId', data: payload);
  }

  static Future<void> updatePushTokenSetting(
      int userId, bool enabled, String? pushToken) async {
    await dio.put('/users/$userId', data: {
      'pushEnabled': enabled,
      'pushToken': enabled ? pushToken : null,
    });
  }
}

String errorMessage(Object e) {
  if (e is DioException) {
    final code = e.response?.statusCode;
    if (code == null) return 'Không kết nối được máy chủ. Kiểm tra mạng và thử lại.';
    if (code == 400) return 'Tên đăng nhập hoặc mật khẩu không đúng.';
    if (code == 401) return 'Phiên đăng nhập đã hết hạn.';
    if (code == 404) return 'Không tìm thấy dữ liệu.';
  }
  return 'Đã có lỗi xảy ra. Vui lòng thử lại.';
}