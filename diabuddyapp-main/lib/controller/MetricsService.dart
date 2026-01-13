import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../const/api_constants.dart';
import 'AuthController.dart';

/// Service to fetch health metrics from the backend API
class MetricsService {
  /// Fetch metrics data from backend
  /// Returns a map of metric names to their data points
  static Future<Map<String, List<MetricDataPoint>>> fetchMetrics({
    required String username,
    required DateTime startDate,
    required DateTime endDate,
    List<String> metrics = const ['glucose', 'pressure', 'heart_rate', 'steps', 'exercise'],
  }) async {
    try {
      final url = Uri.parse(
        '${ApiConstants.getMetrics(username)}?metrics=${metrics.join(',')}&start=${startDate.toString().split(' ')[0]}&end=${endDate.toString().split(' ')[0]}',
      );

      print('Fetching metrics from: $url');

      // Include session token if available so backend can authenticate the request
      String tokenRaw = '';
      try {
        final auth = Get.find<AuthController>();
        tokenRaw = auth.sessionCookie.value.trim();
      } catch (_) {
        tokenRaw = '';
      }

      final headers = <String, String>{'Content-Type': 'application/json'};
      if (tokenRaw.isNotEmpty) {
        if (tokenRaw.contains('=')) {
          headers['Cookie'] = tokenRaw;
        } else {
          headers['Authorization'] = tokenRaw.startsWith('Bearer ') ? tokenRaw : 'Bearer $tokenRaw';
        }
      }

      print('MetricsService: GET $url with headers: ${headers.keys.join(', ')}');

      final response = await http.get(url, headers: headers).timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Request timeout'),
          );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return _parseMetricsResponse(json);
      } else if (response.statusCode == 404) {
        throw Exception('User not found');
      } else {
        throw Exception('Failed to fetch metrics: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching metrics: $e');
      rethrow;
    }
  }

  /// Parse backend response and convert to MetricDataPoint objects
  static Map<String, List<MetricDataPoint>> _parseMetricsResponse(dynamic json) {
    final result = <String, List<MetricDataPoint>>{};

    if (json is! Map) return result;

    final metricsMap = json['metrics'] as Map<String, dynamic>?;
    if (metricsMap == null) return result;

    // Parse glucose data
    if (metricsMap['glucose'] is List) {
      result['glucose'] = (metricsMap['glucose'] as List)
          .map((item) => MetricDataPoint(
                date: DateTime.parse(item['date'] as String),
                value: (item['value'] as num).toDouble(),
                unit: item['unit'] as String? ?? 'mg/dL',
              ))
          .toList();
    }

    // Parse heart_rate data
    if (metricsMap['heart_rate'] is List) {
      result['heart_rate'] = (metricsMap['heart_rate'] as List)
          .map((item) => MetricDataPoint(
                date: DateTime.parse(item['date'] as String),
                value: (item['value'] as num).toDouble(),
                unit: item['unit'] as String? ?? 'bpm',
              ))
          .toList();
    }

    // Parse pressure data (systolic/diastolic)
    if (metricsMap['pressure'] is List) {
      result['pressure'] = (metricsMap['pressure'] as List)
          .map((item) => MetricDataPoint(
                date: DateTime.parse(item['date'] as String),
                value: ((item['systolic'] as num?) ?? 0).toDouble(),
                unit: 'mmHg',
                metadata: {
                  'systolic': item['systolic'],
                  'diastolic': item['diastolic'],
                },
              ))
          .toList();
    }

    // Parse steps data
    if (metricsMap['steps'] is List) {
      result['steps'] = (metricsMap['steps'] as List)
          .map((item) => MetricDataPoint(
                date: DateTime.parse(item['date'] as String),
                value: (item['value'] as num).toDouble(),
                unit: item['unit'] as String? ?? 'steps',
              ))
          .toList();
    }

    // Parse exercise data
    if (metricsMap['exercise'] is List) {
      result['exercise'] = (metricsMap['exercise'] as List)
          .map((item) => MetricDataPoint(
                date: DateTime.parse(item['date'] as String),
                value: (item['value'] as num).toDouble(),
                unit: item['unit'] as String? ?? 'min',
              ))
          .toList();
    }

    return result;
  }
}

/// Data point for a single metric reading
class MetricDataPoint {
  final DateTime date;
  final double value;
  final String unit;
  final Map<String, dynamic>? metadata;

  MetricDataPoint({
    required this.date,
    required this.value,
    required this.unit,
    this.metadata,
  });
}
