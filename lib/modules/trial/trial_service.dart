import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:rxdart/rxdart.dart';
import '../login/login_response_model.dart';
import 'trial_models.dart';

class TrialService {
  // TRIALGROUPID → o gruba ait satırlar
  final trialData$ = BehaviorSubject<Map<int, List<TrialBalanceModel>>>.seeded({});

  Future<void> fetchTrial(
      String date1,
      String date2, {
        int? currencyId,
      }) async {
    final baseUrl = globalApiUrl;
    final url = Uri.parse('${baseUrl}Function/FN_POS_PARK_TRIAL');

    // Parametreleri önce Map olarak kur
    final params = <String, dynamic>{
      'DATE': date1,
      'DATE2': date2,
      'HOTELID': loginResponse?.tenancy?.hotelid,
    };

    // Para birimi seçiliyse ekle, seçili değilse hiç ekleme
    if (currencyId != null) {
      params['REPORT_CURRENCYID'] = currencyId;
    }

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'Action': 'Function',
        'Object': 'FN_POS_PARK_TRIAL',
        'Parameters': params,
        'OrderBy': [
          {'Column': 'null', 'Direction': null}
        ],
        'Where': [],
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

    final decoded = jsonDecode(raw);

    if (decoded is! List || decoded.isEmpty) {
      throw Exception('Unexpected response format');
    }

    final rows = decoded[0];
    if (rows is! List) {
      throw Exception('Unexpected response format');
    }

    // TRIALGROUPID'ye göre grupla — forEach + null kontrolü
    final Map<int, List<TrialBalanceModel>> grouped = {};

    rows.forEach((item) {
      // null/tip kontrolü: satır Map değilse bu turu atla
      if (item is! Map<String, dynamic>) return;

      final row = TrialBalanceModel.fromJson(item);

      // null kontrolü: grup id yoksa bu turu atla
      final groupId = row.trialGroupId;
      if (groupId == null) return;

      // Grup ilk kez geliyorsa boş liste aç
      if (!grouped.containsKey(groupId)) {
        grouped[groupId] = [];
      }
      grouped[groupId]!.add(row);
    });

    // Gruplanmış veriyi yayınla
    trialData$.add(grouped);
  }

  void dispose() {
    trialData$.close();
  }
}