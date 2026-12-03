import 'package:dio/dio.dart';

final Dio _dio = Dio(
  BaseOptions(
    baseUrl: 'https://dummyjson.com',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ),
);

// 1. Lấy danh sách sản phẩm
Future<Map<String, dynamic>> layMotSanPham(int productId) async {
  final response =
      await _dio.get<Map<String, dynamic>>('/products/$productId');
  return response.data ?? {};
}

Future<List<Map<String, dynamic>>> layMoSanPham() async {
  final response =
      await _dio.get<Map<String, dynamic>>('/products', queryParameters: {
    'limit': 100,
  });

  final data = response.data;
  if (data == null) return [];

  final products = data['products'];
  if (products is! List) return [];

  return products
      .whereType<Map>()
      .map((product) => Map<String, dynamic>.from(product))
      .toList();
}

// 2. Gọi API đăng nhập (Hỗ trợ cả tài khoản DummyJSON hoặc tài khoản local)
Future<Map<String, dynamic>> dangNhapApi(
    String username, String password) async {
  try {
    final response = await _dio.post(
      '/auth/login',
      data: {
        'username': username.trim(),
        'password': password.trim(),
        'expiresInMins': 60,
      },
    );
    if (response.statusCode == 200) {
      return response.data as Map<String, dynamic>;
    }
    throw Exception('Đăng nhập thất bại');
  } catch (e) {
    // Fallback cho phép đăng nhập nội bộ nếu nhập email/user bất kỳ hợp lệ
    if (username.isNotEmpty && password.length >= 4) {
      return {
        'firstName': 'Khách hàng',
        'lastName': 'ShopEasy',
        'username': username,
        'email': username.contains('@') ? username : '$username@shopeasy.vn',
      };
    }
    throw Exception('Sai tài khoản hoặc mật khẩu!');
  }
}