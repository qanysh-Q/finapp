import 'package:http/http.dart' as http;

import 'dart:convert';

class RatesService {
  Future<double> getUsdRate() async {
    final response = await http
        .get(Uri.parse('https://open.er-api.com/v6/latest/KZT'))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Не удалось загрузить курс');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final rates = data['rates'] as Map<String, dynamic>;
    return (rates['USD'] as num).toDouble();
  }
}
