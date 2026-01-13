import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../const/AppColors.dart';
import '../controller/AuthController.dart';
import '../controller/HomeController.dart';
import '../Widgets/HomeWidgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late HomeController homeController;

  @override
  void initState() {
    super.initState();
    homeController = Get.put(HomeController());
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final horizontalPadding = (screenWidth * 0.05).clamp(16.0, 32.0);
    final verticalSpacing = (screenHeight * 0.025).clamp(16.0, 24.0);

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Gradient Background
              _buildHeader(screenWidth, screenHeight),
              SizedBox(height: verticalSpacing),

              // Filters are now accessible via the filter button in the Health Overview header

              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Health Overview Section Header with filter button
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Health Overview',
                            style: TextStyle(
                              fontSize: (screenWidth * 0.05).clamp(18.0, 24.0),
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGrey,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _showFilterModal(screenWidth, screenHeight),
                          icon: Icon(Icons.filter_list, color: AppColors.primaryNavy),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.015),

                    // Dynamic Health Charts based on visibility
                    Obx(() {
                      return Column(
                        children: [
                          // Blood Glucose Chart
                          if (homeController.visibleMetrics['Blood Glucose'] ?? false)
                            HomeWidgets.buildHealthChartCard(
                              'Blood Glucose',
                              '${homeController.getLatestValue('Blood Glucose')?.toStringAsFixed(1) ?? 'N/A'} mg/dL',
                              Icons.water_drop_rounded,
                              AppColors.warning,
                              homeController.bloodGlucoseData.value,
                              homeController.getReferenceRange('Blood Glucose'),
                              homeController,
                              screenWidth,
                              screenHeight,
                            ),

                          // Blood Pressure Chart (with both systolic and diastolic)
                          if (homeController.visibleMetrics['Blood Pressure'] ?? false)
                            HomeWidgets.buildHealthChartCard(
                              'Blood Pressure',
                              '${homeController.getLatestValue('Blood Pressure')?.toStringAsFixed(0) ?? 'N/A'}/${homeController.getLatestValue('Blood Pressure Diastolic')?.toStringAsFixed(0) ?? 'N/A'} mmHg',
                              Icons.favorite_rounded,
                              AppColors.error,
                              homeController.bloodPressureSystolicData.value,
                              homeController.getReferenceRange('Blood Pressure'),
                              homeController,
                              screenWidth,
                              screenHeight,
                              secondaryData: homeController.bloodPressureDiastolicData.value,  // Pass diastolic data
                            ),

                          // Heart Rate Chart
                          if (homeController.visibleMetrics['Heart Rate'] ?? false)
                            HomeWidgets.buildHealthChartCard(
                              'Heart Rate',
                              '${homeController.getLatestValue('Heart Rate')?.toStringAsFixed(0) ?? 'N/A'} bpm',
                              Icons.monitor_heart_rounded,
                              const Color(0xFFEC4899),
                              homeController.heartRateData.value,
                              homeController.getReferenceRange('Heart Rate'),
                              homeController,
                              screenWidth,
                              screenHeight,
                            ),

                          // Steps Chart
                          if (homeController.visibleMetrics['Steps'] ?? false)
                            HomeWidgets.buildHealthChartCard(
                              'Steps',
                              '${homeController.getLatestValue('Steps')?.toStringAsFixed(0) ?? 'N/A'} steps',
                              Icons.directions_walk_rounded,
                              AppColors.primarySkyBlue,
                              homeController.stepsData.value,
                              homeController.getReferenceRange('Steps'),
                              homeController,
                              screenWidth,
                              screenHeight,
                            ),

                          // Exercise Chart
                          if (homeController.visibleMetrics['Exercise'] ?? false)
                            HomeWidgets.buildHealthChartCard(
                              'Exercise',
                              '${homeController.getLatestValue('Exercise')?.toStringAsFixed(0) ?? 'N/A'} min',
                              Icons.fitness_center_rounded,
                              const Color(0xFF8B5CF6),
                              homeController.exerciseData.value,
                              homeController.getReferenceRange('Exercise'),
                              homeController,
                              screenWidth,
                              screenHeight,
                            ),

                          // Diet and Weight mini-cards intentionally removed from HomeScreen
                        ],
                      );
                    }),

                    SizedBox(height: verticalSpacing),

                    // Health Summary Report
                    HomeWidgets.buildHealthSummaryReport(screenWidth, screenHeight),

                    SizedBox(height: verticalSpacing),

                    // Motivational Tip Card
                    _buildMotivationalTipCard(screenWidth, screenHeight),

                    SizedBox(height: verticalSpacing),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Header (unchanged)
  Widget _buildHeader(double screenWidth, double screenHeight) {
    final titleFontSize = (screenWidth * 0.06).clamp(22.0, 32.0);
    final subtitleFontSize = (screenWidth * 0.035).clamp(13.0, 16.0);
    final headerPadding = (screenWidth * 0.06).clamp(20.0, 32.0);
    final borderRadius = (screenWidth * 0.08).clamp(24.0, 40.0);

    final auth = Get.find<AuthController>();

    return Obx(() => Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryNavy, Color(0xFF2563EB)],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(borderRadius),
              bottomRight: Radius.circular(borderRadius),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(headerPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, ${auth.fullName.value.isNotEmpty ? auth.fullName.value : (auth.username.value.isNotEmpty ? auth.username.value : 'User')}',
                  style: TextStyle(
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  _formatDate(DateTime.now()),
                  style: TextStyle(
                    fontSize: subtitleFontSize,
                    color: AppColors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  String _formatDate(DateTime d) {
    const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    final wd = weekdays[d.weekday - 1];
    final month = months[d.month - 1];
    return '$wd, $month ${d.day}, ${d.year}';
  }

  // Show filter modal with time filter and metric selector
  void _showFilterModal(double screenWidth, double screenHeight) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: screenWidth * 0.04,
            right: screenWidth * 0.04,
            top: screenHeight * 0.02,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter Diary Entries',
                    style: TextStyle(
                      fontSize: (screenWidth * 0.045).clamp(16.0, 20.0),
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: Icon(Icons.close, color: AppColors.mediumGrey),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.015),
              HomeWidgets.buildTimeFilterBar(homeController, screenWidth, screenHeight),
              SizedBox(height: screenHeight * 0.015),
              HomeWidgets.buildMetricSelector(homeController, screenWidth, screenHeight),
              SizedBox(height: screenHeight * 0.02),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryNavy,
                    foregroundColor: AppColors.white,
                    padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'Apply Filters',
                    style: TextStyle(
                      fontSize: (screenWidth * 0.04).clamp(14.0, 16.0),
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
            ],
          ),
        );
      },
    );
  }

  // Simple mini card for metrics without clinical thresholds
  Widget _buildSimpleMiniCard(
    String title,
    String value,
    IconData icon,
    Color accentColor,
    List<double> graphData,
    double screenWidth,
    double screenHeight,
  ) {
    final cardPadding = (screenWidth * 0.04).clamp(12.0, 20.0);
    final valueFontSize = (screenWidth * 0.045).clamp(16.0, 22.0);
    final titleFontSize = (screenWidth * 0.038).clamp(14.0, 18.0);
    final iconSize = (screenWidth * 0.06).clamp(22.0, 28.0);
    final graphHeight = (screenHeight * 0.08).clamp(50.0, 80.0);

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.02),
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(screenWidth * 0.025),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accentColor, size: iconSize),
                  ),
                  SizedBox(width: screenWidth * 0.03),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                      Text(
                        value,
                        style: TextStyle(
                          fontSize: valueFontSize,
                          fontWeight: FontWeight.bold,
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.02),
          SizedBox(
            height: graphHeight,
            child: CustomPaint(
              painter: MiniGraphPainter(
                data: graphData,
                color: accentColor,
              ),
              child: Container(),
            ),
          ),
        ],
      ),
    );
  }

  // Motivational Tip Card (unchanged)
  Widget _buildMotivationalTipCard(double screenWidth, double screenHeight) {
    final cardPadding = (screenWidth * 0.05).clamp(16.0, 24.0);
    final iconSize = (screenWidth * 0.07).clamp(24.0, 32.0);
    final titleFontSize = (screenWidth * 0.035).clamp(13.0, 16.0);
    final textFontSize = (screenWidth * 0.032).clamp(12.0, 15.0);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.pastelMint,
            AppColors.pastelMint.withOpacity(0.5),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(screenWidth * 0.03),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.lightbulb_rounded,
              color: AppColors.warning,
              size: iconSize,
            ),
          ),
          SizedBox(width: screenWidth * 0.04),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Tip',
                  style: TextStyle(
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryNavy,
                  ),
                ),
                SizedBox(height: screenHeight * 0.005),
                Text(
                  'Stay hydrated! Drinking water helps regulate blood sugar levels.',
                  style: TextStyle(
                    fontSize: textFontSize,
                    color: AppColors.darkGrey,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Mini Graph Painter (unchanged for simple metrics)
class MiniGraphPainter extends CustomPainter {
  final List<double> data;
  final Color color;

  MiniGraphPainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final linePath = Path();
    final width = size.width;
    final height = size.height;
    final stepX = data.length > 1 ? width / (data.length - 1) : width;

    // Normalize data to 0..1 range for safe drawing
    final minVal = data.reduce((a, b) => a < b ? a : b);
    final maxVal = data.reduce((a, b) => a > b ? a : b);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    path.moveTo(0, height);
    final firstNorm = (data[0] - minVal) / range;
    linePath.moveTo(0, height - (firstNorm * height));

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final norm = (data[i] - minVal) / range;
      final y = height - (norm * height);

      if (i == 0) {
        path.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        linePath.lineTo(x, y);
      }
    }

    path.lineTo(width, height);
    path.close();

    canvas.drawPath(path, paint);
    canvas.drawPath(linePath, linePaint);

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final norm = (data[i] - minVal) / range;
      final y = height - (norm * height);
      canvas.drawCircle(Offset(x, y), 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}