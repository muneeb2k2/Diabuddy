import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../const/AppColors.dart';
import '../controller/HomeController.dart';
import 'dart:math' as math;

class HomeWidgets {
  // ⏱️ Time Filter Bar
  static Widget buildTimeFilterBar(HomeController controller, double screenWidth, double screenHeight) {
    return Container(
      height: (screenHeight * 0.055).clamp(44.0, 56.0),
      margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Obx(() => Row(
            children: controller.timeFilters.map((filter) {
              final isSelected = controller.selectedTimeFilter.value == filter;
              return Expanded(
                child: GestureDetector(
                  onTap: () => controller.updateTimeFilter(filter),
                  child: Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryNavy : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        filter,
                        style: TextStyle(
                          fontSize: (screenWidth * 0.032).clamp(11.0, 14.0),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? AppColors.white : AppColors.mediumGrey,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          )),
    );
  }

  // 👁️ Metric Visibility Selector
  static Widget buildMetricSelector(HomeController controller, double screenWidth, double screenHeight) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
      padding: EdgeInsets.all((screenWidth * 0.04).clamp(12.0, 18.0)),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.tune_rounded,
                color: AppColors.primaryNavy,
                size: (screenWidth * 0.05).clamp(18.0, 24.0),
              ),
              SizedBox(width: screenWidth * 0.02),
              Text(
                'Select Metrics to Display',
                style: TextStyle(
                  fontSize: (screenWidth * 0.038).clamp(14.0, 17.0),
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryNavy,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.015),
          Obx(() => Wrap(
                spacing: screenWidth * 0.02,
                runSpacing: screenHeight * 0.01,
                children: controller.visibleMetrics.keys.map((metric) {
                  final isSelected = controller.visibleMetrics[metric]!;
                  return FilterChip(
                    label: Text(metric),
                    selected: isSelected,
                    onSelected: (_) => controller.toggleMetricVisibility(metric),
                    backgroundColor: AppColors.lightGrey,
                    selectedColor: AppColors.primarySkyBlue.withOpacity(0.3),
                    checkmarkColor: AppColors.primaryNavy,
                    labelStyle: TextStyle(
                      fontSize: (screenWidth * 0.032).clamp(11.0, 14.0),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected ? AppColors.primaryNavy : AppColors.mediumGrey,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? AppColors.primaryNavy : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                  );
                }).toList(),
              )),
        ],
      ),
    );
  }

  // 📊 Enhanced Health Chart Card with Detailed Statistics
  static Widget buildHealthChartCard(
    String title,
    String currentValue,
    IconData icon,
    Color accentColor,
    List<HealthDataPoint> data,
    HealthReferenceRange referenceRange,
    HomeController controller,
    double screenWidth,
    double screenHeight, {
    List<HealthDataPoint>? secondaryData, // For diastolic pressure
  }) {
    final cardPadding = (screenWidth * 0.04).clamp(12.0, 20.0);
    final titleFontSize = (screenWidth * 0.042).clamp(15.0, 19.0);
    final valueFontSize = (screenWidth * 0.055).clamp(20.0, 26.0);
    final iconSize = (screenWidth * 0.065).clamp(24.0, 30.0);

    // Calculate statistics
    final stats = _calculateStats(data);
    final latestValue = data.isNotEmpty ? data.last.value : 0.0;
    final status = controller.getHealthStatus(title, latestValue);
    final trend = _calculateTrend(data);

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.02),
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Icon, Title, Value and Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(screenWidth * 0.028),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: accentColor.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(icon, color: accentColor, size: iconSize),
                    ),
                    SizedBox(width: screenWidth * 0.035),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: titleFontSize,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryNavy,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.004),
                          Text(
                            currentValue,
                            style: TextStyle(
                              fontSize: valueFontSize,
                              fontWeight: FontWeight.w900,
                              color: _getStatusColor(status),
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Status Badge with Trend Indicator
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.035,
                      vertical: screenHeight * 0.01,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(status).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _getStatusColor(status).withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getStatusIcon(status),
                          size: (screenWidth * 0.035).clamp(12.0, 16.0),
                          color: _getStatusColor(status),
                        ),
                        SizedBox(width: screenWidth * 0.015),
                        Text(
                          _getStatusText(status),
                          style: TextStyle(
                            fontSize: (screenWidth * 0.032).clamp(12.0, 15.0),
                            fontWeight: FontWeight.bold,
                            color: _getStatusColor(status),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.008),
                  // Trend indicator
                  _buildTrendIndicator(trend, screenWidth),
                ],
              ),
            ],
          ),
          
          SizedBox(height: screenHeight * 0.025),

          // Statistics Cards Row
          _buildStatsRow(stats, referenceRange, screenWidth, screenHeight),
          
          SizedBox(height: screenHeight * 0.02),

          // Enhanced Chart with Grid, Axes, and Reference Lines
          SizedBox(
            height: (screenHeight * 0.28).clamp(180.0, 280.0),
            child: CustomPaint(
              painter: EnhancedHealthChartPainter(
                data: data,
                referenceRange: referenceRange,
                accentColor: accentColor,
                controller: controller,
                metricName: title,
                secondaryData: secondaryData,
                secondaryColor: title == 'Blood Pressure' ? Colors.blue : null,
              ),
              child: Container(),
            ),
          ),

          SizedBox(height: screenHeight * 0.018),

          // Detailed Legend with Reference Values
          _buildDetailedLegend(referenceRange, screenWidth, screenHeight),
        ],
      ),
    );
  }

  // Statistics Row
  static Widget _buildStatsRow(
    Map<String, double> stats,
    HealthReferenceRange referenceRange,
    double screenWidth,
    double screenHeight,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Average',
            stats['average']?.toStringAsFixed(1) ?? 'N/A',
            Icons.show_chart,
            AppColors.primarySkyBlue,
            screenWidth,
            screenHeight,
          ),
        ),
        SizedBox(width: screenWidth * 0.02),
        Expanded(
          child: _buildStatCard(
            'Min',
            stats['min']?.toStringAsFixed(1) ?? 'N/A',
            Icons.arrow_downward,
            AppColors.success,
            screenWidth,
            screenHeight,
          ),
        ),
        SizedBox(width: screenWidth * 0.02),
        Expanded(
          child: _buildStatCard(
            'Max',
            stats['max']?.toStringAsFixed(1) ?? 'N/A',
            Icons.arrow_upward,
            AppColors.error,
            screenWidth,
            screenHeight,
          ),
        ),
      ],
    );
  }

  static Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: screenHeight * 0.012,
        horizontal: screenWidth * 0.025,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: (screenWidth * 0.045).clamp(16.0, 20.0), color: color),
          SizedBox(height: screenHeight * 0.006),
          Text(
            value,
            style: TextStyle(
              fontSize: (screenWidth * 0.038).clamp(14.0, 17.0),
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: (screenWidth * 0.028).clamp(10.0, 13.0),
              color: AppColors.mediumGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Trend Indicator
  static Widget _buildTrendIndicator(String trend, double screenWidth) {
    IconData icon;
    Color color;
    
    if (trend == 'Improving') {
      icon = Icons.trending_up;
      color = AppColors.success;
    } else if (trend == 'Declining') {
      icon = Icons.trending_down;
      color = AppColors.error;
    } else {
      icon = Icons.trending_flat;
      color = AppColors.mediumGrey;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.025,
        vertical: screenWidth * 0.01,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: (screenWidth * 0.035).clamp(12.0, 16.0), color: color),
          SizedBox(width: screenWidth * 0.01),
          Text(
            trend,
            style: TextStyle(
              fontSize: (screenWidth * 0.028).clamp(10.0, 13.0),
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Detailed Legend
  static Widget _buildDetailedLegend(
    HealthReferenceRange referenceRange,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.03),
      decoration: BoxDecoration(
        color: AppColors.lightGrey.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reference Ranges',
            style: TextStyle(
              fontSize: (screenWidth * 0.032).clamp(12.0, 15.0),
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildLegendItem(
                'Good',
                '${referenceRange.goodMin.toStringAsFixed(0)}-${referenceRange.goodMax.toStringAsFixed(0)}',
                AppColors.success,
                screenWidth,
              ),
              _buildLegendItem(
                'Moderate',
                '${referenceRange.goodMax.toStringAsFixed(0)}-${referenceRange.borderlineMax.toStringAsFixed(0)}',
                AppColors.warning,
                screenWidth,
              ),
              _buildLegendItem(
                'Poor',
                '>${referenceRange.borderlineMax.toStringAsFixed(0)}',
                AppColors.error,
                screenWidth,
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _buildLegendItem(String label, String range, Color color, double screenWidth) {
    return Column(
      children: [
        Container(
          width: (screenWidth * 0.05).clamp(16.0, 20.0),
          height: (screenWidth * 0.05).clamp(16.0, 20.0),
          decoration: BoxDecoration(
            color: color.withOpacity(0.25),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color, width: 2),
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: (screenWidth * 0.028).clamp(10.0, 13.0),
            color: AppColors.darkGrey,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          range,
          style: TextStyle(
            fontSize: (screenWidth * 0.024).clamp(9.0, 11.0),
            color: AppColors.mediumGrey,
          ),
        ),
      ],
    );
  }

  // Health Summary Report
  static Widget buildHealthSummaryReport(double screenWidth, double screenHeight) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
      padding: EdgeInsets.all((screenWidth * 0.04).clamp(14.0, 20.0)),
      decoration: BoxDecoration(
        color: AppColors.lightBlue.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primarySkyBlue.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.primaryNavy,
            size: (screenWidth * 0.05).clamp(18.0, 24.0),
          ),
          SizedBox(width: screenWidth * 0.03),
          Expanded(
            child: Text(
              'To evaluate health patterns, reference medical ranges are shown. Values are classified as Good, Moderate, or Poor based on clinically accepted thresholds.',
              style: TextStyle(
                fontSize: (screenWidth * 0.032).clamp(12.0, 15.0),
                color: AppColors.darkGrey,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper: Calculate statistics
  static Map<String, double> _calculateStats(List<HealthDataPoint> data) {
    if (data.isEmpty) {
      return {'average': 0, 'min': 0, 'max': 0};
    }

    final values = data.map((d) => d.value).toList();
    final sum = values.reduce((a, b) => a + b);
    final average = sum / values.length;
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);

    return {
      'average': average,
      'min': min,
      'max': max,
    };
  }

  // Helper: Calculate trend
  static String _calculateTrend(List<HealthDataPoint> data) {
    if (data.length < 3) return 'Stable';

    final recentValues = data.sublist(math.max(0, data.length - 5));
    final firstHalf = recentValues.sublist(0, recentValues.length ~/ 2);
    final secondHalf = recentValues.sublist(recentValues.length ~/ 2);

    final firstAvg = firstHalf.map((d) => d.value).reduce((a, b) => a + b) / firstHalf.length;
    final secondAvg = secondHalf.map((d) => d.value).reduce((a, b) => a + b) / secondHalf.length;

    final change = ((secondAvg - firstAvg) / firstAvg * 100).abs();

    if (change < 5) return 'Stable';
    return secondAvg > firstAvg ? 'Improving' : 'Declining';
  }

  // Helper: Get color based on health status
  static Color _getStatusColor(HealthStatus status) {
    switch (status) {
      case HealthStatus.good:
        return AppColors.success;
      case HealthStatus.borderline:
        return AppColors.warning;
      case HealthStatus.poor:
        return AppColors.error;
    }
  }

  // Helper: Get icon based on health status
  static IconData _getStatusIcon(HealthStatus status) {
    switch (status) {
      case HealthStatus.good:
        return Icons.check_circle;
      case HealthStatus.borderline:
        return Icons.warning_amber;
      case HealthStatus.poor:
        return Icons.error;
    }
  }

  // Helper: Get text label for health status
  static String _getStatusText(HealthStatus status) {
    switch (status) {
      case HealthStatus.good:
        return 'Good';
      case HealthStatus.borderline:
        return 'Moderate';
      case HealthStatus.poor:
        return 'Poor';
    }
  }
}

// 🎨 Enhanced Custom Painter with Grid, Axes, and Value Labels
class EnhancedHealthChartPainter extends CustomPainter {
  final List<HealthDataPoint> data;
  final HealthReferenceRange referenceRange;
  final Color accentColor;
  final HomeController controller;
  final String metricName;
  final List<HealthDataPoint>? secondaryData;
  final Color? secondaryColor;

  EnhancedHealthChartPainter({
    required this.data,
    required this.referenceRange,
    required this.accentColor,
    required this.controller,
    required this.metricName,
    this.secondaryData,
    this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final width = size.width - 50; // Leave space for Y-axis labels
    final height = size.height - 30; // Leave space for X-axis labels
    final leftPadding = 45.0;
    final bottomPadding = 25.0;

    // Calculate value range
    final values = data.map((d) => d.value).toList();
    final double maxValue = values.reduce((a, b) => a > b ? a : b);
    final double minValue = values.reduce((a, b) => a < b ? a : b);
    final double valueRange = maxValue - minValue;
    final double padding = valueRange * 0.15;

    final double chartMax = maxValue + padding;
    final double chartMin = (minValue - padding).clamp(0, double.infinity);
    double chartRange = chartMax - chartMin;

    if (chartRange == 0 || chartRange.isInfinite || chartRange.isNaN) {
      chartRange = 1.0;
    }

    if (data.length == 1) {
      final x = leftPadding + width / 2;
      final normalizedValue = (data[0].value - chartMin) / chartRange;
      final y = height - (normalizedValue * height);

      final paint = Paint()..color = accentColor..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), 5.0, paint);
      
      _drawYAxisLabels(canvas, size, chartMin, chartMax, leftPadding);
      return;
    }

    // Draw background zones
    _drawReferenceZones(canvas, width, height, chartMin, chartRange, leftPadding);

    // Draw grid lines
    _drawEnhancedGrid(canvas, width, height, leftPadding, bottomPadding);

    // Draw Y-axis labels
    _drawYAxisLabels(canvas, size, chartMin, chartMax, leftPadding);

    // Draw X-axis (time) labels
    _drawXAxisLabels(canvas, size, leftPadding, bottomPadding, width);

    // Draw reference lines
    _drawReferenceLines(canvas, width, height, chartMin, chartRange, leftPadding);

    // Draw data line and area
    _drawDataLine(canvas, width, height, chartMin, chartRange, leftPadding);

    // Draw data points with values
    _drawDataPointsWithLabels(canvas, width, height, chartMin, chartRange, leftPadding);
  }

  void _drawReferenceZones(
    Canvas canvas,
    double width,
    double height,
    double chartMin,
    double chartRange,
    double leftPadding,
  ) {
    final goodMinY = height - ((referenceRange.goodMin - chartMin) / chartRange * height);
    final goodMaxY = height - ((referenceRange.goodMax - chartMin) / chartRange * height);
    final borderlineMaxY = height - ((referenceRange.borderlineMax - chartMin) / chartRange * height);

    // Good zone
    if (goodMinY >= 0 && goodMaxY <= height) {
      final goodPaint = Paint()
        ..color = AppColors.success.withOpacity(0.12)
        ..style = PaintingStyle.fill;
      canvas.drawRect(
        Rect.fromLTRB(leftPadding, goodMaxY.clamp(0, height), leftPadding + width, goodMinY.clamp(0, height)),
        goodPaint,
      );
    }

    // Borderline zone
    if (goodMaxY >= 0 && borderlineMaxY <= height) {
      final borderlinePaint = Paint()
        ..color = AppColors.warning.withOpacity(0.12)
        ..style = PaintingStyle.fill;
      canvas.drawRect(
        Rect.fromLTRB(leftPadding, borderlineMaxY.clamp(0, height), leftPadding + width, goodMaxY.clamp(0, height)),
        borderlinePaint,
      );
    }

    // Poor zone
    if (borderlineMaxY > 0) {
      final poorPaint = Paint()
        ..color = AppColors.error.withOpacity(0.12)
        ..style = PaintingStyle.fill;
      canvas.drawRect(
        Rect.fromLTRB(leftPadding, 0, leftPadding + width, borderlineMaxY.clamp(0, height)),
        poorPaint,
      );
    }
  }

  void _drawEnhancedGrid(Canvas canvas, double width, double height, double leftPadding, double bottomPadding) {
    final gridPaint = Paint()
      ..color = AppColors.lightGrey.withOpacity(0.4)
      ..strokeWidth = 1;

    final dashedPaint = Paint()
      ..color = AppColors.lightGrey.withOpacity(0.6)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Horizontal grid lines
    for (int i = 0; i <= 5; i++) {
      final y = (height / 5) * i;
      _drawDashedLine(canvas, Offset(leftPadding, y), Offset(leftPadding + width, y), dashedPaint);
    }

    // Vertical grid lines
    final verticalLines = data.length > 7 ? 7 : data.length;
    for (int i = 0; i <= verticalLines; i++) {
      final x = leftPadding + (width / verticalLines) * i;
      _drawDashedLine(canvas, Offset(x, 0), Offset(x, height), gridPaint);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    double distance = (end - start).distance;
    double dashCount = distance / (dashWidth + dashSpace);

    for (int i = 0; i < dashCount; i++) {
      double startX = start.dx + (end.dx - start.dx) * (i * (dashWidth + dashSpace) / distance);
      double startY = start.dy + (end.dy - start.dy) * (i * (dashWidth + dashSpace) / distance);
      double endX = start.dx + (end.dx - start.dx) * ((i * (dashWidth + dashSpace) + dashWidth) / distance);
      double endY = start.dy + (end.dy - start.dy) * ((i * (dashWidth + dashSpace) + dashWidth) / distance);
      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
    }
  }

  void _drawYAxisLabels(Canvas canvas, Size size, double chartMin, double chartMax, double leftPadding) {
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.right,
    );

    for (int i = 0; i <= 5; i++) {
      final value = chartMin + (chartMax - chartMin) * (i / 5);
      final y = size.height - 30 - ((size.height - 30) / 5) * i;

      textPainter.text = TextSpan(
        text: value.toStringAsFixed(0),
        style: TextStyle(
          color: AppColors.mediumGrey,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(leftPadding - textPainter.width - 8, y - textPainter.height / 2));
    }
  }

  // Continue from Part 1 - Add these methods to EnhancedHealthChartPainter class

  void _drawXAxisLabels(Canvas canvas, Size size, double leftPadding, double bottomPadding, double width) {
    if (data.length < 2) return;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    final labelsToShow = data.length > 7 ? 7 : data.length;
    final step = (data.length / labelsToShow).ceil();

    for (int i = 0; i < data.length; i += step) {
      final x = leftPadding + (width / (data.length - 1)) * i;
      final date = data[i].date;
      final label = '${date.month}/${date.day}';

      textPainter.text = TextSpan(
        text: label,
        style: TextStyle(
          color: AppColors.mediumGrey,
          fontSize: 9,
          fontWeight: FontWeight.w500,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x - textPainter.width / 2, size.height - 20));
    }
  }

  void _drawReferenceLines(
    Canvas canvas,
    double width,
    double height,
    double chartMin,
    double chartRange,
    double leftPadding,
  ) {
    final goodMaxY = height - ((referenceRange.goodMax - chartMin) / chartRange * height);
    final borderlineMaxY = height - ((referenceRange.borderlineMax - chartMin) / chartRange * height);

    // Good range upper line
    final goodLinePaint = Paint()
      ..color = AppColors.success
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    _drawDashedLine(
      canvas,
      Offset(leftPadding, goodMaxY),
      Offset(leftPadding + width, goodMaxY),
      goodLinePaint,
    );

    // Borderline threshold line
    final borderlineLinePaint = Paint()
      ..color = AppColors.warning
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    _drawDashedLine(
      canvas,
      Offset(leftPadding, borderlineMaxY),
      Offset(leftPadding + width, borderlineMaxY),
      borderlineLinePaint,
    );
  }

  void _drawDataLine(
    Canvas canvas,
    double width,
    double height,
    double chartMin,
    double chartRange,
    double leftPadding,
  ) {
    final stepX = data.length > 1 ? width / (data.length - 1) : width;

    // Draw primary data (systolic)
    final areaPath = Path();
    final linePath = Path();

    areaPath.moveTo(leftPadding, height);

    for (int i = 0; i < data.length; i++) {
      final x = leftPadding + i * stepX;
      final normalizedValue = chartRange != 0 ? (data[i].value - chartMin) / chartRange : 0.5;
      final y = height - (normalizedValue * height);

      if (i == 0) {
        linePath.moveTo(x, y);
        areaPath.lineTo(x, y);
      } else {
        linePath.lineTo(x, y);
        areaPath.lineTo(x, y);
      }
    }

    areaPath.lineTo(leftPadding + width, height);
    areaPath.close();

    // Gradient area fill
    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          accentColor.withOpacity(0.3),
          accentColor.withOpacity(0.05),
        ],
        ).createShader(Rect.fromLTRB(leftPadding, 0, leftPadding + width, height))
      ..style = PaintingStyle.fill;
    canvas.drawPath(areaPath, gradientPaint);

    // Solid line with shadow
    final shadowPaint = Paint()
      ..color = accentColor.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawPath(linePath, shadowPaint);

    final linePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, linePaint);

    // Draw secondary data (diastolic) if available
    if (secondaryData != null && secondaryData!.isNotEmpty && secondaryColor != null) {
      final secondaryLinePath = Path();
      
      for (int i = 0; i < secondaryData!.length; i++) {
        final x = leftPadding + i * stepX;
        final normalizedValue = chartRange != 0 ? (secondaryData![i].value - chartMin) / chartRange : 0.3;
        final y = height - (normalizedValue * height);

        if (i == 0) {
          secondaryLinePath.moveTo(x, y);
        } else {
          secondaryLinePath.lineTo(x, y);
        }
      }

      // Secondary line shadow
      final secondaryShadowPaint = Paint()
        ..color = secondaryColor!.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawPath(secondaryLinePath, secondaryShadowPaint);

      // Secondary line
      final secondaryLinePaint = Paint()
        ..color = secondaryColor!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(secondaryLinePath, secondaryLinePaint);
    }
  }

  void _drawDataPointsWithLabels(
    Canvas canvas,
    double width,
    double height,
    double chartMin,
    double chartRange,
    double leftPadding,
  ) {
    final stepX = data.length > 1 ? width / (data.length - 1) : width;

    // Draw primary data points (systolic)
    for (int i = 0; i < data.length; i++) {
      final x = leftPadding + i * stepX;
      final normalizedValue = chartRange != 0 ? (data[i].value - chartMin) / chartRange : 0.5;
      final y = height - (normalizedValue * height);

      final status = controller.getHealthStatus(metricName, data[i].value);
      final pointColor = _getStatusColor(status);

      // Outer glow
      final outerPaint = Paint()
        ..color = pointColor.withOpacity(0.25)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), 8, outerPaint);

      // Middle ring
      final middlePaint = Paint()
        ..color = pointColor.withOpacity(0.5)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), 6, middlePaint);

      // Inner point
      final innerPaint = Paint()
        ..color = pointColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), 4.5, innerPaint);

      // White center
      final centerPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), 2, centerPaint);

      // Draw value label for some points (not all to avoid crowding)
      if (i == 0 || i == data.length - 1 || i % (data.length > 10 ? 3 : 2) == 0) {
        // For blood pressure, show both systolic and diastolic
        String labelText;
        if (metricName == 'Blood Pressure' && secondaryData != null && i < secondaryData!.length) {
          labelText = '${data[i].value.toStringAsFixed(0)}/${secondaryData![i].value.toStringAsFixed(0)}';
        } else {
          labelText = data[i].value.toStringAsFixed(0);
        }

        final textPainter = TextPainter(
          text: TextSpan(
            text: labelText,
            style: TextStyle(
              color: pointColor,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              backgroundColor: Colors.white.withOpacity(0.85),
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        
        // Position label above or below point based on position
        final labelY = y < height / 2 ? y + 12 : y - 12 - textPainter.height;
        textPainter.paint(canvas, Offset(x - textPainter.width / 2, labelY));
      }
    }

    // Draw secondary data points (diastolic) if available
    if (secondaryData != null && secondaryData!.isNotEmpty && secondaryColor != null) {
      for (int i = 0; i < secondaryData!.length; i++) {
        final x = leftPadding + i * stepX;
        final normalizedValue = chartRange != 0 ? (secondaryData![i].value - chartMin) / chartRange : 0.3;
        final y = height - (normalizedValue * height);

        // Smaller points for diastolic
        // Outer glow
        final outerPaint = Paint()
          ..color = secondaryColor!.withOpacity(0.25)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(x, y), 6, outerPaint);

        // Inner point
        final innerPaint = Paint()
          ..color = secondaryColor!
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(x, y), 4, innerPaint);

        // White center
        final centerPaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(x, y), 1.5, centerPaint);
      }
    }
  }

  Color _getStatusColor(HealthStatus status) {
    switch (status) {
      case HealthStatus.good:
        return AppColors.success;
      case HealthStatus.borderline:
        return AppColors.warning;
      case HealthStatus.poor:
        return AppColors.error;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}