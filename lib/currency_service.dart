// currency_service.dart
// This file talks to an external API to get the live USD -> EGP rate
import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyService {
  // free API, no key needed, returns rates for 1 USD
  static const String _url = 'https://open.er-api.com/v6/latest/USD';

  // returns how many EGP equals 1 USD
  static Future<double> getUsdToEgp() async {
    final response = await http.get(Uri.parse(_url));

    // if the server did not answer with 200, we stop
    if (response.statusCode != 200) {
      throw Exception('API error: ${response.statusCode}');
    }

    // the body is JSON, we decode it to a map
    final data = jsonDecode(response.body);

    // rates is a map of currency code -> value
    final rates = data['rates'];
    if (rates == null || rates['EGP'] == null) {
      throw Exception('EGP rate not found');
    }

    return (rates['EGP'] as num).toDouble();
  }
}
