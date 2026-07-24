import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'login_response_model.dart';

class LoginService {
  static const String masterUrl = 'https://wololo.elektraweb.com/GetEndpoint';

  Future<bool> masterLogin(String hotelId) async {
    try {
      final response = await http.post(
        Uri.parse(masterUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'Action': 'GetEndpoint',
          'Fields': ['TENANTUID', 'API_URL', 'USE_IDP'],
          'Tenant': hotelId,
        }),
      ).timeout(const Duration(seconds: 10));

      final decoded = json.decode(utf8.decode(response.bodyBytes));
      final rec = _firstMap(decoded);

      final fetchedUrl = rec?['API_URL']?.toString();
      final success = rec?['SUCCESS'];

      if (response.statusCode == 200 &&
          fetchedUrl != null &&
          fetchedUrl.isNotEmpty &&
          (success == null || success == 1)) {
        globalApiUrl =
        fetchedUrl.endsWith('/') ? fetchedUrl : '$fetchedUrl/';
        return true;
      }
      return false;
    } catch (e) {
      if (kDebugMode) print('masterLogin error: $e');
      return false;
    }
  }

  Map<String, dynamic>? _firstMap(dynamic data) {
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is List) {
      for (final e in data) {
        final m = _firstMap(e);
        if (m != null) return m;
      }
    }
    return null;
  }

  Future<bool> login(String tenant, String username, String password) async {

    final url = Uri.parse('${globalApiUrl}Login');



    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'Action': 'Login',
        'Usercode': username,
        'Password': password,
        'Tenant': tenant,
      }),
    ).timeout(const Duration(seconds: 10));

    final data =
    jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final result = LoginResponse.fromJson(data);



    if (result.success == true) {
      loginResponse = result;
      return true;
    }
    return false;
  }

  void logout() {
    loginResponse = null;
    globalApiUrl = null;
  }
}