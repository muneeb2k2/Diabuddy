import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../const/AppColors.dart';
import '../controller/AuthController.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    // 🎯 Get screen dimensions for responsive design
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // 📱 Determine device type
    final bool isTablet = screenWidth > 600;
    final bool isLargeTablet = screenWidth > 900;

    // 📐 Calculate responsive values
    final horizontalPadding = (screenWidth * 0.05).clamp(16.0, 32.0);
    final verticalSpacing = (screenHeight * 0.025).clamp(16.0, 24.0);

    // Grid crossAxisCount - more columns on larger screens
    final gridCrossAxisCount = isLargeTablet ? 4 : (isTablet ? 3 : 2);

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Gradient Background
              _buildHeader(screenWidth, screenHeight),

              Padding(
                padding: EdgeInsets.all(horizontalPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Today's Summary Card
                    _buildTodaySummaryCard(screenWidth, screenHeight),
                    SizedBox(height: verticalSpacing),

                    // Latest Entry Preview
                    _buildLatestEntryCard(screenWidth, screenHeight),
                    SizedBox(height: verticalSpacing),

                    // Health Overview Section with Charts
                    Text(
                      'Health Overview',
                      style: TextStyle(
                        fontSize: (screenWidth * 0.045).clamp(16.0, 22.0),
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGrey,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.015),

                    // Grid of Mini Cards with Charts - Responsive columns
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: gridCrossAxisCount,
                      mainAxisSpacing: screenWidth * 0.03,
                      crossAxisSpacing: screenWidth * 0.03,
                      childAspectRatio: isTablet ? 1.0 : 1.1,
                      children: [
                        _buildMiniCard(
                          'Blood Glucose',
                          '120 mg/dL',
                          Icons.water_drop_rounded,
                          AppColors.warning,
                          0.7,
                          screenWidth,
                          screenHeight,
                        ),
                        _buildMiniCard(
                          'Blood Pressure',
                          '120/80',
                          Icons.favorite_rounded,
                          AppColors.error,
                          0.6,
                          screenWidth,
                          screenHeight,
                        ),
                        _buildMiniCard(
                          'Exercise',
                          '45 min',
                          Icons.fitness_center_rounded,
                          const Color(0xFF8B5CF6),
                          0.5,
                          screenWidth,
                          screenHeight,
                        ),
                        _buildMiniCard(
                          'Steps',
                          '8,432',
                          Icons.directions_walk_rounded,
                          AppColors.primarySkyBlue,
                          0.84,
                          screenWidth,
                          screenHeight,
                        ),
                        _buildMiniCard(
                          'Diet',
                          '1,850 kcal',
                          Icons.restaurant_rounded,
                          AppColors.warning,
                          0.75,
                          screenWidth,
                          screenHeight,
                        ),
                        _buildMiniCard(
                          'Weight',
                          '72.5 kg',
                          Icons.scale_rounded,
                          const Color(0xFF06B6D4),
                          0.65,
                          screenWidth,
                          screenHeight,
                        ),
                      ],
                    ),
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

  // 🎨 Responsive Header
  Widget _buildHeader(double screenWidth, double screenHeight) {
    final titleFontSize = (screenWidth * 0.07).clamp(24.0, 36.0);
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
              'Welcome, ${auth.fullName.value.isNotEmpty ? auth.fullName.value : (auth.username.value.isNotEmpty ? auth.username.value : '')}',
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
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final wd = weekdays[d.weekday - 1];
    final month = months[d.month - 1];
    return '$wd, $month ${d.day}, ${d.year}';
  }

  // 📊 Responsive Today's Summary Card
  Widget _buildTodaySummaryCard(double screenWidth, double screenHeight) {
    final cardPadding = (screenWidth * 0.05).clamp(16.0, 24.0);
    final titleFontSize = (screenWidth * 0.045).clamp(16.0, 22.0);
    final iconSize = (screenWidth * 0.05).clamp(18.0, 24.0);

    return Container(
      width: double.infinity,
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
            children: [
              Container(
                padding: EdgeInsets.all(screenWidth * 0.02),
                decoration: BoxDecoration(
                  color: AppColors.primarySkyBlue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.calendar_today_rounded,
                  color: AppColors.primaryNavy,
                  size: iconSize,
                ),
              ),
              SizedBox(width: screenWidth * 0.03),
              Text(
                "Today's Summary",
                style: TextStyle(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryNavy,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.02),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem('Entries', '5', Icons.edit_note_rounded, screenWidth, screenHeight),
              _buildSummaryDivider(screenHeight),
              _buildSummaryItem('Avg Glucose', '5.6', Icons.water_drop_outlined, screenWidth, screenHeight),
              _buildSummaryDivider(screenHeight),
              _buildSummaryItem('Calories', '1,850', Icons.restaurant_outlined, screenWidth, screenHeight),
            ],
          ),
        ],
      ),
    );
  }

  // 📈 Responsive Summary Item
  Widget _buildSummaryItem(String label, String value, IconData icon, double screenWidth, double screenHeight) {
    final iconSize = (screenWidth * 0.06).clamp(20.0, 28.0);
    final valueFontSize = (screenWidth * 0.045).clamp(16.0, 22.0);
    final labelFontSize = (screenWidth * 0.03).clamp(11.0, 14.0);

    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.primaryNavy, size: iconSize),
          SizedBox(height: screenHeight * 0.01),
          Text(
            value,
            style: TextStyle(
              fontSize: valueFontSize,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: screenHeight * 0.005),
          Text(
            label,
            style: TextStyle(
              fontSize: labelFontSize,
              color: AppColors.mediumGrey,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // 📏 Responsive Divider
  Widget _buildSummaryDivider(double screenHeight) {
    return Container(
      height: (screenHeight * 0.05).clamp(30.0, 50.0),
      width: 1,
      color: AppColors.lightGrey,
    );
  }

  // 📝 Responsive Latest Entry Card
  Widget _buildLatestEntryCard(double screenWidth, double screenHeight) {
    final cardPadding = (screenWidth * 0.05).clamp(16.0, 24.0);
    final titleFontSize = (screenWidth * 0.04).clamp(14.0, 18.0);
    final valueFontSize = (screenWidth * 0.05).clamp(18.0, 24.0);
    final labelFontSize = (screenWidth * 0.035).clamp(13.0, 16.0);
    final iconSize = (screenWidth * 0.06).clamp(22.0, 28.0);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.lightBlue, AppColors.white],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.softSkyBlue, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Latest Entry',
                style: TextStyle(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryNavy,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.008,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Normal',
                  style: TextStyle(
                    fontSize: (screenWidth * 0.03).clamp(11.0, 14.0),
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.02),
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(screenWidth * 0.03),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.water_drop_rounded,
                  color: AppColors.warning,
                  size: iconSize,
                ),
              ),
              SizedBox(width: screenWidth * 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Blood Glucose',
                      style: TextStyle(
                        fontSize: labelFontSize,
                        color: AppColors.mediumGrey,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.005),
                    Text(
                      '5.8 mmol/L',
                      style: TextStyle(
                        fontSize: valueFontSize,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '2 hours ago',
                style: TextStyle(
                  fontSize: (screenWidth * 0.03).clamp(11.0, 14.0),
                  color: AppColors.mediumGrey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 💳 Responsive Mini Card with Graph
  Widget _buildMiniCard(
      String title,
      String value,
      IconData icon,
      Color accentColor,
      double progress,
      double screenWidth,
      double screenHeight,
      ) {
    final cardPadding = (screenWidth * 0.04).clamp(12.0, 20.0);
    final valueFontSize = (screenWidth * 0.045).clamp(16.0, 22.0);
    final titleFontSize = (screenWidth * 0.032).clamp(12.0, 15.0);
    final iconSize = (screenWidth * 0.05).clamp(18.0, 24.0);
    final graphHeight = (screenHeight * 0.05).clamp(30.0, 50.0);

    // Generate sample data for mini graph
    final List<double> graphData = _generateGraphData(title);

    return Container(
      padding: EdgeInsets.all(cardPadding),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(screenWidth * 0.02),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: accentColor, size: iconSize),
              ),
              Flexible(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: valueFontSize,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryNavy,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.01),
          Text(
            title,
            style: TextStyle(
              fontSize: titleFontSize,
              color: AppColors.mediumGrey,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: screenHeight * 0.01),
          // Mini Line Graph - Responsive height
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

  // 💡 Responsive Motivational Tip Card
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

  // 📊 Generate sample graph data
  List<double> _generateGraphData(String title) {
    // Generate different patterns for different health metrics
    switch (title) {
      case 'Blood Glucose':
        return [0.6, 0.7, 0.5, 0.8, 0.7, 0.6, 0.7];
      case 'Blood Pressure':
        return [0.5, 0.6, 0.6, 0.5, 0.6, 0.7, 0.6];
      case 'Exercise':
        return [0.3, 0.5, 0.4, 0.6, 0.5, 0.7, 0.5];
      case 'Steps':
        return [0.7, 0.8, 0.6, 0.9, 0.85, 0.75, 0.84];
      case 'Diet':
        return [0.6, 0.7, 0.8, 0.7, 0.75, 0.8, 0.75];
      case 'Weight':
        return [0.7, 0.68, 0.66, 0.65, 0.64, 0.65, 0.65];
      default:
        return [0.5, 0.6, 0.7, 0.6, 0.8, 0.7, 0.6];
    }
  }
}

// 🎨 Custom Painter for Mini Line Graph (No changes needed - already responsive)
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
    final stepX = width / (data.length - 1);

    // Start from bottom left
    path.moveTo(0, height);
    linePath.moveTo(0, height - (data[0] * height));

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = height - (data[i] * height);

      if (i == 0) {
        path.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        linePath.lineTo(x, y);
      }
    }

    // Complete the fill path
    path.lineTo(width, height);
    path.close();

    // Draw filled area
    canvas.drawPath(path, paint);

    // Draw line on top
    canvas.drawPath(linePath, linePaint);

    // Draw dots at data points
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = height - (data[i] * height);
      canvas.drawCircle(Offset(x, y), 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
