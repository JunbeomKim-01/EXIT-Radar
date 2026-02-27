import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:3000',
  );

  testWidgets('Backend smoke test', (tester) async {
    final client = http.Client();
    try {
      // health
      final health = await client.get(Uri.parse('$baseUrl/health'));
      expect(health.statusCode, 200);
      final healthBody = jsonDecode(health.body) as Map<String, dynamic>;
      expect(healthBody['ok'], true);

      // auth
      final auth = await client.post(Uri.parse('$baseUrl/auth/anon'));
      expect(auth.statusCode, 200);
      final authBody = jsonDecode(auth.body) as Map<String, dynamic>;
      final userId = (authBody['userId'] ?? '').toString();
      expect(userId.isNotEmpty, true);

      final headers = {
        'Content-Type': 'application/json',
        'x-user-id': userId,
      };

      // watchlist put
      final put = await client.put(
        Uri.parse('$baseUrl/watchlist'),
        headers: headers,
        body: jsonEncode({'tickers': ['NVDA', 'AAPL', 'TSLA']}),
      );
      expect(put.statusCode, 200);

      // home
      final home = await client.get(Uri.parse('$baseUrl/home'), headers: headers);
      expect(home.statusCode, 200);
      final homeBody = jsonDecode(home.body) as Map<String, dynamic>;
      expect(homeBody.containsKey('portfolioBand'), true);

      // signals
      final sigUri = Uri.parse('$baseUrl/signals')
          .replace(queryParameters: {'type': 'all', 'limit': '20'});
      final sig = await client.get(sigUri, headers: headers);
      expect(sig.statusCode, 200);
      final sigBody = jsonDecode(sig.body) as Map<String, dynamic>;
      expect(sigBody['items'] is List, true);
    } finally {
      client.close();
    }
  });
}