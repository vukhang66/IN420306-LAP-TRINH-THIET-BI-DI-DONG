import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Bước 1: Lấy dữ liệu ngẫu nhiên từ CatFact API bằng GET
  static Future<String?> getRandomFact() async {
    final Uri url = Uri.parse('https://catfact.ninja/fact');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return data['fact'] as String?;
      } else {
        throw Exception('Lỗi máy chủ: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Không thể kết nối tới máy chủ: $e');
    }
  }

  // Bước 3: Hàm Đăng ký gửi yêu cầu POST
  static Future<String?> registerAPI(
      String name,
      String email,
      String password,
      ) async {
    final Uri url = Uri.parse(
      'http://restapi.adequateshop.com/api/authaccount/registration',
    );
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      if (response.body.isEmpty) {
        return 'Máy chủ không trả về dữ liệu (HTTP ${response.statusCode}).';
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['code'] == 0) {
        return null; // Thành công
      } else {
        return data['message']?.toString() ?? 'Đăng ký thất bại!';
      }
    } catch (e) {
      return 'Lỗi kết nối hoặc dữ liệu không hợp lệ: $e';
    }
  }

  // Bước 3: Hàm Đăng nhập gửi yêu cầu POST
  static Future<String?> loginAPI(String email, String password) async {
    final Uri url = Uri.parse(
      'http://restapi.adequateshop.com/api/authaccount/login',
    );
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.body.isEmpty) {
        return 'Máy chủ không trả về dữ liệu (HTTP ${response.statusCode}).';
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['code'] == 0) {
        return null; // Thành công
      } else {
        return data['message']?.toString() ?? 'Sai email hoặc mật khẩu!';
      }
    } catch (e) {
      return 'Lỗi kết nối hoặc dữ liệu không hợp lệ: $e';
    }
  }
}