import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:3000',
  );

  // 백엔드에 맞게 바꿔도 되는 테스트용 기본값
  const testTicker = 'NVDA';
  const testUserId = 'test-user-001';
  const testDeviceToken = 'test-device-token-001';
  const internalSecret = String.fromEnvironment(
    'INTERNAL_SECRET',
    defaultValue: 'dev-internal-secret',
  );

  Map<String, String> jsonHeaders({
    String? userId,
    String? internalKey,
  }) {
    return {
      'Content-Type': 'application/json',
      if (userId != null) 'x-user-id': userId,
      if (internalKey != null) 'x-internal-secret': internalKey,
    };
  }

  Future<dynamic> decodeJsonResponse(
      http.Response response,
      List<int> allowedStatusCodes,
      ) async {
    expect(
      allowedStatusCodes.contains(response.statusCode),
      true,
      reason: 'status=${response.statusCode}, body=${response.body}',
    );

    if (response.body.trim().isEmpty) {
      return null;
    }

    try {
      return jsonDecode(response.body);
    } catch (_) {
      fail('JSON 디코딩 실패: status=${response.statusCode}, body=${response.body}');
    }
  }

  Future<void> expectJsonMap(
      http.Response response,
      List<int> allowedStatusCodes,
      ) async {
    final decoded = await decodeJsonResponse(response, allowedStatusCodes);
    expect(
      decoded is Map<String, dynamic>,
      true,
      reason: '응답이 JSON Map 형식이 아닙니다. body=${response.body}',
    );
  }

  Future<void> expectJsonListOrMap(
      http.Response response,
      List<int> allowedStatusCodes,
      ) async {
    final decoded = await decodeJsonResponse(response, allowedStatusCodes);
    expect(
      decoded is Map<String, dynamic> || decoded is List,
      true,
      reason: '응답이 JSON Map/List 형식이 아닙니다. body=${response.body}',
    );
  }

  group('Node.js Backend API Smoke Tests', () {
    late http.Client client;

    setUp(() {
      client = http.Client();
    });

    tearDown(() {
      client.close();
    });

    test('GET /health', () async {
      final res = await client.get(Uri.parse('$baseUrl/health'));
      print(res.body);
      await expectJsonMap(res, [200]);
    });

    test('GET /v1/radar/feed', () async {
      final res = await client.get(
        Uri.parse('$baseUrl/v1/radar/feed'),
        headers: jsonHeaders(userId: testUserId),
      );
      print(res.body);
      await expectJsonListOrMap(res, [200]);
    });

    test('GET /v1/watchlist', () async {
      final res = await client.get(
        Uri.parse('$baseUrl/v1/watchlist'),
        headers: jsonHeaders(userId: testUserId),
      );
      await expectJsonListOrMap(res, [200]);

      print(res.body);
    });

    test('POST /v1/watchlist', () async {
      final res = await client.post(
        Uri.parse('$baseUrl/v1/watchlist'),
        headers: jsonHeaders(userId: testUserId),
        body: jsonEncode({
          'ticker': testTicker,
        }),
      );
      print(res.body);
      await expectJsonListOrMap(res, [200, 201]);
    });

    test('DELETE /v1/watchlist/$testTicker', () async {
      final res = await client.delete(
        Uri.parse('$baseUrl/v1/watchlist/$testTicker'),
        headers: jsonHeaders(userId: testUserId),
      );

      expect(
        [200, 204].contains(res.statusCode),
        true,
        reason: 'status=${res.statusCode}, body=${res.body}',
      );

      if (res.body.trim().isNotEmpty) {
        final decoded = jsonDecode(res.body);
        expect(decoded is Map<String, dynamic> || decoded is List, true);
      }
    });

    test('GET /v1/tickers/$testTicker/summary', () async {
      final res = await client.get(
        Uri.parse('$baseUrl/v1/tickers/$testTicker/summary'),
        headers: jsonHeaders(userId: testUserId),
      );
      print(res.body);
      await expectJsonMap(res, [200]);
    });

    test('GET /v1/tickers/$testTicker/signals', () async {
      final res = await client.get(
        Uri.parse('$baseUrl/v1/tickers/$testTicker/signals'),
        headers: jsonHeaders(userId: testUserId),
      );
      await expectJsonListOrMap(res, [200]);
    });

    test('GET /v1/tickers/$testTicker/insiders', () async {
      final res = await client.get(
        Uri.parse('$baseUrl/v1/tickers/$testTicker/insiders'),
        headers: jsonHeaders(userId: testUserId),
      );
      print(res.body);
      await expectJsonListOrMap(res, [200]);
    });

    test('GET /v1/tickers/$testTicker/price-history', () async {
      final uri = Uri.parse('$baseUrl/v1/tickers/$testTicker/price-history')
          .replace(queryParameters: {
        'range': '3m',
      });
      final res = await client.get(
        uri,
        headers: jsonHeaders(userId: testUserId),
      );
      await expectJsonListOrMap(res, [200]);
    });

    test('GET /v1/tickers/$testTicker/institutions', () async {
      final res = await client.get(
        Uri.parse('$baseUrl/v1/tickers/$testTicker/institutions'),
        headers: jsonHeaders(userId: testUserId),
      );
      await expectJsonListOrMap(res, [200]);
    });

    test('GET /v1/alerts', () async {
      final res = await client.get(
        Uri.parse('$baseUrl/v1/alerts'),
        headers: jsonHeaders(userId: testUserId),
      );
      await expectJsonListOrMap(res, [200]);
    });

    test('POST /v1/devices/register', () async {
      final res = await client.post(
        Uri.parse('$baseUrl/v1/devices/register'),
        headers: jsonHeaders(userId: testUserId),
        body: jsonEncode({
          'token': testDeviceToken,
          'platform': 'ios',
        }),
      );

      await expectJsonListOrMap(res, [200, 201]);
    });

    test('POST /v1/internal/sync/$testTicker', () async {
      final res = await client.post(
        Uri.parse('$baseUrl/v1/internal/sync/$testTicker'),
        headers: jsonHeaders(internalKey: internalSecret),
      );

      await expectJsonListOrMap(res, [200, 202]);
    });

    test('POST /v1/internal/refresh-watchlist', () async {
      final res = await client.post(
        Uri.parse('$baseUrl/v1/internal/refresh-watchlist'),
        headers: jsonHeaders(internalKey: internalSecret),
      );

      await expectJsonListOrMap(res, [200, 202]);
    });
  });
}