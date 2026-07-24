import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dashboard_models.dart';
import '../login/login_response_model.dart';

class DashboardService {

  Future<DashboardData> fetchDashboard(String date1, String date2) async {
    final baseUrl = globalApiUrl;
    final url = Uri.parse('${baseUrl}Execute/SP_POS_PARK_DASHBOARD');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'Parameters': {
          'DATE1': date1,
          'DATE2': date2,
          'HOTELID': loginResponse?.tenancy?.hotelid,
        },
        'Action': 'Execute',
        'Object': 'SP_POS_PARK_DASHBOARD',
        'LoginToken': loginResponse?.loginToken,
      }),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Server error: ${response.statusCode}');
    }

    final raw = utf8.decode(response.bodyBytes);
    if (raw.isEmpty) {
      throw Exception('Empty response from server');
    }

    final data = jsonDecode(raw);

    if (data is! List) {
      throw Exception('Unexpected response format');
    }

    return DashboardData.fromJson(data);
  }
}