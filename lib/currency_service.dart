// currency_service.dart
// This file talks to an external API to get the live USD -> EGP rate
import 'dart:convert';
import 'package:http/http.dart' as http;
//all inside it cons
class CurrencyService {
  // free API, no key needed, returns rates for 1 USD
  static const String _url = 'https://open.er-api.com/v6/latest/USD';

  // returns how many EGP equals 1 USD
  static Future<double> getUsdToEgp() async {
    final response = await http.get(Uri.parse(_url));

    // if the server did not answer with 200, we have problem we stop
    if (response.statusCode != 200) {
      throw Exception('API error: ${response.statusCode}');
    }

    // the body is JSON, we benfokio decode it w jsonDecode become map
    // dic(name,variable)
    final data = jsonDecode(response.body);

    // in response have(rate) is map foe all cions->var
    final rates = data['rates'];
    if (rates == null || rates['EGP'] == null) {
      throw Exception('EGP rate not found');
    }
    //take var egp change to double and returns it
    //this is cost thatis show in card
    return (rates['EGP'] as num).toDouble();
  }
}
