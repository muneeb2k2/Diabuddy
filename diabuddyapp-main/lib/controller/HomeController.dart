import 'package:get/get.dart';
import 'MetricsService.dart';
import 'AuthController.dart';

class HomeController extends GetxController {
  // Time filter options
  var selectedTimeFilter = 'All Time'.obs;
  final List<String> timeFilters = [
    'All Time',
    'Today',
    'This Week',
    'This Month',
  ];

  // Metric visibility toggles
  var visibleMetrics =
      <String, bool>{
        'Blood Glucose': true,
        'Blood Pressure': true,
        'Heart Rate': true,
        'Steps': true,
        'Exercise': true,
        'Diet': true,
        'Weight': true,
      }.obs;

  // Data for each metric
  var bloodGlucoseData = <HealthDataPoint>[].obs;
  var bloodPressureSystolicData =
      <HealthDataPoint>[].obs; // Systolic (top number)
  var bloodPressureDiastolicData =
      <HealthDataPoint>[].obs; // Diastolic (bottom number)
  var heartRateData = <HealthDataPoint>[].obs;
  var stepsData = <HealthDataPoint>[].obs;
  var exerciseData = <HealthDataPoint>[].obs;
  var dietData = <HealthDataPoint>[].obs;
  var weightData = <HealthDataPoint>[].obs;

  var isLoading = false.obs;
  var error = ''.obs;
  String? _currentUsername;

  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      // Get username from AuthController or storage
      final authController = Get.find<AuthController>();
      _currentUsername =
          authController.username.value.isNotEmpty
              ? authController.username.value
              : null;

      if (_currentUsername != null) {
        await fetchMetricsData();
      } else {
        // Fallback to sample data if no user logged in
        _generateSampleData();
      }
    } catch (e) {
      print('Error initializing data: $e');
      _generateSampleData(); // Fallback to sample data
    }
  }

  Future<void> fetchMetricsData() async {
    if (_currentUsername == null) {
      _generateSampleData();
      return;
    }

    isLoading.value = true;
    error.value = '';

    try {
      final now = DateTime.now();
      DateTime startDate;

      switch (selectedTimeFilter.value) {
        case 'Today':
          startDate = DateTime(now.year, now.month, now.day);
          break;
        case 'This Week':
          startDate = now.subtract(const Duration(days: 7));
          break;
        case 'This Month':
          startDate = now.subtract(const Duration(days: 30));
          break;
        case 'All Time':
        default:
          startDate = now.subtract(const Duration(days: 365));
          break;
      }

      final data = await MetricsService.fetchMetrics(
        username: _currentUsername!,
        startDate: startDate,
        endDate: now,
      );

      // Convert fetched data to HealthDataPoint objects
      if (data.containsKey('glucose')) {
        bloodGlucoseData.value =
            data['glucose']!
                .map(
                  (p) => HealthDataPoint(
                    date: p.date,
                    value: p.value,
                    unit: p.unit,
                  ),
                )
                .toList();
      }

      // Handle blood pressure: MetricsService returns a single 'pressure' list
      // with systolic as the primary value and diastolic stored in metadata.
      if (data.containsKey('pressure')) {
        final pressureList = data['pressure']!;

        bloodPressureSystolicData.value = pressureList
            .map(
              (p) => HealthDataPoint(
                date: p.date,
                value: p.value,
                unit: p.unit ?? 'mmHg',
              ),
            )
            .toList();

        bloodPressureDiastolicData.value = pressureList
            .map(
              (p) {
                final meta = p.metadata;
                final diastolicVal = (meta != null && meta['diastolic'] != null)
                    ? (meta['diastolic'] as num).toDouble()
                    : 0.0;

                return HealthDataPoint(
                  date: p.date,
                  value: diastolicVal,
                  unit: p.unit ?? 'mmHg',
                );
              },
            )
            .toList();
      }

      if (data.containsKey('heart_rate')) {
        heartRateData.value =
            data['heart_rate']!
                .map(
                  (p) => HealthDataPoint(
                    date: p.date,
                    value: p.value,
                    unit: p.unit,
                  ),
                )
                .toList();
      }

      if (data.containsKey('steps')) {
        stepsData.value =
            data['steps']!
                .map(
                  (p) => HealthDataPoint(
                    date: p.date,
                    value: p.value,
                    unit: p.unit,
                  ),
                )
                .toList();
      }

      if (data.containsKey('exercise')) {
        exerciseData.value =
            data['exercise']!
                .map(
                  (p) => HealthDataPoint(
                    date: p.date,
                    value: p.value,
                    unit: p.unit,
                  ),
                )
                .toList();
      }

      // If data is empty, use sample data
      if (bloodGlucoseData.isEmpty &&
          bloodPressureSystolicData.isEmpty &&
          heartRateData.isEmpty &&
          stepsData.isEmpty &&
          exerciseData.isEmpty) {
        _generateSampleData(startDate: startDate);
      }
    } catch (e) {
      error.value = 'Failed to fetch metrics: $e';
      print('Error fetching metrics: $e');
      _generateSampleData(); // Fallback to sample data on error
    } finally {
      isLoading.value = false;
    }
  }

  // Toggle metric visibility
  void toggleMetricVisibility(String metric) {
    visibleMetrics[metric] = !visibleMetrics[metric]!;
    visibleMetrics.refresh();
  }

  // Update time filter and refetch data
  void updateTimeFilter(String filter) {
    selectedTimeFilter.value = filter;
    fetchMetricsData(); // Refetch data with new time filter
  }

  // Generate sample data (fallback)
  void _generateSampleData({DateTime? startDate}) {
    final now = DateTime.now();
    final start = startDate ?? now.subtract(const Duration(days: 30));

    bloodGlucoseData.value = _generateDataPoints(start, now, 80, 180, 'mg/dL');
    bloodPressureSystolicData.value = _generateDataPoints(
      start,
      now,
      110,
      140,
      'mmHg',
    );
    bloodPressureDiastolicData.value = _generateDataPoints(
      start,
      now,
      70,
      90,
      'mmHg',
    );
    heartRateData.value = _generateDataPoints(start, now, 60, 110, 'bpm');
    stepsData.value = _generateDataPoints(start, now, 3000, 12000, 'steps');
    exerciseData.value = _generateDataPoints(start, now, 10, 60, 'min');
    dietData.value = _generateDataPoints(start, now, 1500, 2500, 'kcal');
    weightData.value = _generateDataPoints(start, now, 70, 75, 'kg');
  }

  List<HealthDataPoint> _generateDataPoints(
    DateTime start,
    DateTime end,
    double minValue,
    double maxValue,
    String unit,
  ) {
    final points = <HealthDataPoint>[];
    final days = end.difference(start).inDays;

    for (int i = 0; i <= days; i++) {
      final date = start.add(Duration(days: i));
      final value = minValue + (maxValue - minValue) * (0.3 + (i % 7) / 10);
      points.add(HealthDataPoint(date: date, value: value, unit: unit));
    }

    return points;
  }

  // Get health status based on metric and value
  HealthStatus getHealthStatus(String metric, double value) {
    switch (metric) {
      case 'Blood Glucose':
        if (value >= 80 && value <= 130) return HealthStatus.good;
        if (value > 130 && value <= 180) return HealthStatus.borderline;
        return HealthStatus.poor;

      case 'Blood Pressure':
        // Assuming systolic value
        if (value < 120) return HealthStatus.good;
        if (value >= 120 && value < 140) return HealthStatus.borderline;
        return HealthStatus.poor;

      case 'Heart Rate':
        if (value >= 60 && value <= 90) return HealthStatus.good;
        if (value > 90 && value <= 110) return HealthStatus.borderline;
        return HealthStatus.poor;

      case 'Steps':
        if (value >= 10000) return HealthStatus.good;
        if (value >= 5000 && value < 10000) return HealthStatus.borderline;
        return HealthStatus.poor;

      case 'Exercise':
        if (value > 30) return HealthStatus.good;
        if (value >= 15 && value <= 30) return HealthStatus.borderline;
        return HealthStatus.poor;

      default:
        return HealthStatus.good;
    }
  }

  // Get combined blood pressure status (considers both systolic and diastolic)
  HealthStatus getBloodPressureStatus() {
    if (bloodPressureSystolicData.isEmpty ||
        bloodPressureDiastolicData.isEmpty) {
      return HealthStatus.good;
    }

    final systolic = bloodPressureSystolicData.last.value;
    final diastolic = bloodPressureDiastolicData.last.value;

    // Normal: <120 AND <80
    if (systolic < 120 && diastolic < 80) return HealthStatus.good;

    // Elevated/Stage 1: 120-139 OR 80-89
    if ((systolic >= 120 && systolic < 140) ||
        (diastolic >= 80 && diastolic < 90)) {
      return HealthStatus.borderline;
    }

    // Stage 2+: ≥140 OR ≥90
    return HealthStatus.poor;
  }

  // Get reference ranges for each metric
  HealthReferenceRange getReferenceRange(String metric) {
    switch (metric) {
      case 'Blood Glucose':
        return HealthReferenceRange(
          goodMin: 80,
          goodMax: 130,
          borderlineMax: 180,
          unit: 'mg/dL',
        );
      case 'Blood Pressure':
        return HealthReferenceRange(
          goodMin: 60,
          goodMax: 120,
          borderlineMax: 140,
          unit: 'mmHg',
        );
      case 'Heart Rate':
        return HealthReferenceRange(
          goodMin: 60,
          goodMax: 90,
          borderlineMax: 110,
          unit: 'bpm',
        );
      case 'Steps':
        return HealthReferenceRange(
          goodMin: 7000,
          goodMax: 15000,
          borderlineMax: 7000,
          unit: 'steps',
        );
      case 'Exercise':
        return HealthReferenceRange(
          goodMin: 30,
          goodMax: 90,
          borderlineMax: 30,
          unit: 'min',
        );
      default:
        return HealthReferenceRange(
          goodMin: 0,
          goodMax: 100,
          borderlineMax: 150,
          unit: '',
        );
    }
  }

  // Get latest value for a metric
  double? getLatestValue(String metric) {
    switch (metric) {
      case 'Blood Glucose':
        return bloodGlucoseData.isNotEmpty ? bloodGlucoseData.last.value : null;
      case 'Blood Pressure':
        return bloodPressureSystolicData.isNotEmpty
            ? bloodPressureSystolicData.last.value
            : null;
      case 'Blood Pressure Diastolic':
        return bloodPressureDiastolicData.isNotEmpty
            ? bloodPressureDiastolicData.last.value
            : null;
      case 'Heart Rate':
        return heartRateData.isNotEmpty ? heartRateData.last.value : null;
      case 'Steps':
        return stepsData.isNotEmpty ? stepsData.last.value : null;
      case 'Exercise':
        return exerciseData.isNotEmpty ? exerciseData.last.value : null;
      default:
        return null;
    }
  }
}

// Data models
class HealthDataPoint {
  final DateTime date;
  final double value;
  final String unit;

  HealthDataPoint({
    required this.date,
    required this.value,
    required this.unit,
  });
}

class HealthReferenceRange {
  final double goodMin;
  final double goodMax;
  final double borderlineMax;
  final String unit;

  HealthReferenceRange({
    required this.goodMin,
    required this.goodMax,
    required this.borderlineMax,
    required this.unit,
  });
}

enum HealthStatus { good, borderline, poor }
