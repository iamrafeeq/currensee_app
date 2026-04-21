import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ExchangeService {

  static const String _apiKey = 'e10478ac376ee16342786244';

  Future<double?> getExchangeRate({
    required String from,
    required String to,
  }) async {
    try {
      final url = Uri.parse(
        'https://v6.exchangerate-api.com/v6/$_apiKey/pair/$from/$to',
      );

      print('Calling URL: $url');

      final response = await http
          .get(url)
          .timeout(const Duration(seconds: 10));

      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['result'] == 'success') {
          final rate = data['conversion_rate'];
          return (rate as num).toDouble();
        } else {
          print('API error: ${data['error-type']}');
          return null;
        }
      }
      return null;

    } on SocketException {
      print('No internet connection');
      return null;
    } on TimeoutException {
      print('Request timed out');
      return null;
    } catch (e) {
      print('Error: $e');
      return null;
    }
  }
}