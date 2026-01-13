import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../const/AppColors.dart';
import '../controller/AuthController.dart';
import '../controller/DiaryController.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  // Filter state
  String _selectedFilter = 'All';
  final Set<String> _selectedDataTypes = {};

  // Diary data fetched from backend
  List<DiaryEntry> _allDiaryEntries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDiaryEntries();
    try {
      final dc = Get.put(DiaryController());
      ever(dc.refreshCounter, (_) {
        _fetchDiaryEntries();
      });
    } catch (_) {}
  }

  Future<void> _fetchDiaryEntries() async {
    setState(() => _isLoading = true);
    try {
      final auth = Get.find<AuthController>();
      String username = auth.username.value.trim();
      if (username.isEmpty && auth.email.value.trim().isNotEmpty) {
        final email = auth.email.value.trim();
        if (email.contains('@')) username = email.split('@')[0];
      }
      if (username.isEmpty) {
        // nothing to fetch
        setState(() {
          _allDiaryEntries = [];
          _isLoading = false;
        });
        return;
      }

      // Try multiple host candidates and print which is used
      final candidates = <String>['http://127.0.0.1:8000'];
      if (!kIsWeb) {
        try {
          if (Platform.isAndroid) candidates.insert(0, 'http://10.0.2.2:8000');
        } catch (_) {}
      }
      // Add manual LAN IP candidate if needed (replace with your PC IP)
      // candidates.add('http://192.168.1.42:8000');

      Uri? successfulUri;
      http.Response? resp;

      // include session cookie or token if present
      final headers = <String, String>{};
      try {
        final s = auth.sessionCookie.value.trim();
        if (s.isNotEmpty) {
          if (s.toLowerCase().startsWith('bearer ')) {
            headers['Authorization'] = s;
          } else if (s.contains('=')) {
            headers['Cookie'] = s;
          } else if (s.contains('.') || s.length > 40) {
            headers['Authorization'] = 'Bearer $s';
          } else {
            headers['Cookie'] = s;
          }
        }
      } catch (_) {}
      final offsetStr = DateTime.now().timeZoneOffset.inMinutes.toString();
      try {
        if (!kIsWeb) headers['X-TZ-Offset-Minutes'] = offsetStr;
      } catch (_) {}

      for (final base in candidates) {
        final tryUri = kIsWeb
            ? Uri.parse('$base/api/user/$username/diary/get/?tz_offset=$offsetStr')
            : Uri.parse('$base/api/user/$username/diary/get/');
        try {
          // ignore: avoid_print
          print('Trying $tryUri');
        } catch (_) {}
        try {
          resp = await http.get(tryUri, headers: headers).timeout(const Duration(seconds: 10));
          try {
            // ignore: avoid_print
            print('Got ${resp.statusCode} from $tryUri');
          } catch (_) {}
          if (resp.statusCode >= 200 && resp.statusCode < 300) {
            successfulUri = tryUri;
            break;
          }
        } catch (e) {
          try {
            // ignore: avoid_print
            print('Request to $tryUri failed: $e');
          } catch (_) {}
          // try next candidate
        }
      }

      if (resp == null) {
        throw Exception('All host candidates failed');
      }

      try {
        // ignore: avoid_print
        print('Diary response: ${resp.statusCode} ${resp.body} (from ${successfulUri ?? 'unknown'})');
      } catch (_) {}

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final body = jsonDecode(resp.body);
        List items = [];
        if (body is Map) {
          if (body['diary'] is List) {
            items = List.from(body['diary']);
          } else if (body['diaries'] is List) items = List.from(body['diaries']);
          else if (body['results'] is List) items = List.from(body['results']);
          else {
            // Maybe single diary object wrapped
            if (body.containsKey('id') || body.containsKey('date')) items = [body];
          }
        } else if (body is List) {
          items = body;
        }

        final List<DiaryEntry> parsed = [];
        try {
          // debug: show items length and sample
          // ignore: avoid_print
          print('Diary parsing: items.length=${items.length}');
          if (items.isNotEmpty) {
            // ignore: avoid_print
            print('Diary parsing sample item keys=${(items[0] is Map) ? (items[0] as Map).keys.toList() : items[0].runtimeType}');
          }
        } catch (_) {}
        for (final it in items) {
          if (it is! Map) continue;
          final map = Map<String, dynamic>.from(it);
          // Prefer server-provided client-local timestamps if present
          String? localTs = map['created_at_local']?.toString()
                           ?? map['updated_at_local']?.toString()
                           ?? map['created_at']?.toString()
                           ?? map['updated_at']?.toString()
                           ?? map['date']?.toString();

          DateTime date = DateTime.now();
          if (localTs != null && localTs.isNotEmpty) {
            try {
              date = DateTime.parse(localTs);
            } catch (_) {
              // fallback to numeric timestamp parsing
              try {
                final n = int.parse(localTs);
                final ms = (n < 10000000000) ? n * 1000 : n;
                date = DateTime.fromMillisecondsSinceEpoch(ms);
              } catch (_) {}
            }
          }

          // build fields
          GlucoseData? g;
          if (map['glucose_level'] != null) {
            final val = double.tryParse(map['glucose_level'].toString()) ?? double.tryParse(map['glucose_level'].toString()) ;
            final unit = (map['glucose_unit'] ?? map['glucoseUnit'] ?? '').toString();
            if (val != null) g = GlucoseData(value: val, unit: unit.isNotEmpty ? unit : '');
          }

          BPData? bp;
          if (map['systolic'] != null || map['diastolic'] != null) {
            final s = int.tryParse(map['systolic']?.toString() ?? '') ;
            final d = int.tryParse(map['diastolic']?.toString() ?? '');
            final p = int.tryParse(map['pulse_rate']?.toString() ?? map['pulse']?.toString() ?? '');
            if (s != null && d != null) bp = BPData(systolic: s, diastolic: d, pulse: p ?? 0);
          }

          WeightData? wt;
          if (map['weight'] != null) {
            final w = double.tryParse(map['weight'].toString());
            final unit = (map['weight_unit'] ?? map['weightUnit'] ?? '').toString();
            final bf = double.tryParse(map['body_fat_percentage']?.toString() ?? '');
            if (w != null) wt = WeightData(weight: w, unit: unit.isNotEmpty ? unit : '', bodyFat: bf);
          }

          DietData? diet;
          if (map['diet'] != null) diet = DietData(description: map['diet'].toString());

          MedicationData? med;
          if (map['medication'] != null) med = MedicationData(name: map['medication'].toString());

          ExerciseData? ex;
          if (map['exercise_steps'] != null || map['exercise_time_minutes'] != null) {
            final steps = int.tryParse(map['exercise_steps']?.toString() ?? '');
            final time = int.tryParse(map['exercise_time_minutes']?.toString() ?? map['exercise_time']?.toString() ?? '');
            if (steps != null || time != null) ex = ExerciseData(steps: steps ?? 0, time: time ?? 0);
          }

          final notes = map['notes']?.toString() ?? map['note']?.toString();

          parsed.add(DiaryEntry(
            id: (map['id'] ?? map['pk'] ?? '').toString(),
            date: date,
            glucoseData: g,
            bpData: bp,
            weightData: wt,
            dietData: diet,
            medicationData: med,
            exerciseData: ex,
            notes: notes != null && notes.isNotEmpty ? notes : null,
          ));
        }

        // Sort by date desc
        parsed.sort((a, b) => b.date.compareTo(a.date));

        setState(() {
          _allDiaryEntries = parsed;
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      try {
        // ignore: avoid_print
        print('Failed fetching diary: $e');
      } catch (_) {}
    }

    setState(() {
      _allDiaryEntries = [];
      _isLoading = false;
    });
  }

  List<DiaryEntry> get _filteredDiaryEntries {
    List<DiaryEntry> filtered = List.from(_allDiaryEntries);

    // Apply time filter
    final now = DateTime.now();
    switch (_selectedFilter) {
      case 'Today':
        filtered = filtered.where((entry) {
          final today = DateTime(now.year, now.month, now.day);
          final entryDate = DateTime(entry.date.year, entry.date.month, entry.date.day);
          return entryDate == today;
        }).toList();
        break;
      case 'This Week':
        final weekAgo = now.subtract(const Duration(days: 7));
        filtered = filtered.where((entry) => entry.date.isAfter(weekAgo)).toList();
        break;
      case 'This Month':
        filtered = filtered.where((entry) {
          return entry.date.year == now.year && entry.date.month == now.month;
        }).toList();
        break;
    }

    // Apply data type filter
    if (_selectedDataTypes.isNotEmpty) {
      filtered = filtered.where((entry) {
        if (_selectedDataTypes.contains('Glucose') && entry.glucoseData != null) return true;
        if (_selectedDataTypes.contains('BP') && entry.bpData != null) return true;
        if (_selectedDataTypes.contains('Weight') && entry.weightData != null) return true;
        if (_selectedDataTypes.contains('Diet') && entry.dietData != null) return true;
        if (_selectedDataTypes.contains('Medication') && entry.medicationData != null) return true;
        if (_selectedDataTypes.contains('Exercise') && entry.exerciseData != null) return true;
        if (_selectedDataTypes.contains('Notes') && entry.notes != null) return true;
        return false;
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions using MediaQuery
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;

    // Calculate responsive values based on screen size
    final bool isSmallScreen = screenWidth < 360; // Small phones
    final bool isLargeScreen = screenWidth > 600; // Tablets and larger devices

    // Responsive padding calculations
    final double horizontalPadding = isSmallScreen ? 12.0 :
    isLargeScreen ? 24.0 : 20.0;
    final double cardPadding = isSmallScreen ? 12.0 : 16.0;

    // Responsive font sizes
    final double titleFontSize = isSmallScreen ? 18.0 :
    isLargeScreen ? 22.0 : 20.0;
    final double bodyFontSize = isSmallScreen ? 14.0 :
    isLargeScreen ? 16.0 : 15.0;
    final double smallFontSize = isSmallScreen ? 10.0 :
    isLargeScreen ? 12.0 : 11.0;

    // Responsive icon sizes
    final double appBarIconSize = isSmallScreen ? 20.0 :
    isLargeScreen ? 26.0 : 24.0;
    final double detailIconSize = isSmallScreen ? 16.0 :
    isLargeScreen ? 20.0 : 18.0;

    // Responsive spacing
    final double smallSpacing = isSmallScreen ? 4.0 : 8.0;
    final double mediumSpacing = isSmallScreen ? 8.0 : 12.0;
    final double largeSpacing = isSmallScreen ? 12.0 : 16.0;

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryNavy,
        title: Text(
          'Health Diary',
          style: TextStyle(
            color: AppColors.white,
            fontSize: titleFontSize,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list_rounded,
                color: AppColors.white,
                size: appBarIconSize),
            onPressed: _showFilterBottomSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          // Active Filters Display
          if (_selectedFilter != 'All' || _selectedDataTypes.isNotEmpty)
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: isSmallScreen ? 8.0 : 12.0
              ),
              color: AppColors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Active Filters:',
                        style: TextStyle(
                          fontSize: smallFontSize,
                          fontWeight: FontWeight.w600,
                          color: AppColors.mediumGrey,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedFilter = 'All';
                            _selectedDataTypes.clear();
                          });
                        },
                        child: Text(
                          'Clear All',
                          style: TextStyle(
                            fontSize: smallFontSize,
                            color: AppColors.primaryNavy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: smallSpacing),
                  Wrap(
                    spacing: smallSpacing,
                    runSpacing: smallSpacing,
                    children: [
                      if (_selectedFilter != 'All')
                        _buildActiveFilterChip(
                          _selectedFilter,
                              () {
                            setState(() => _selectedFilter = 'All');
                          },
                          smallFontSize: smallFontSize,
                        ),
                      ..._selectedDataTypes.map((type) => _buildActiveFilterChip(
                        type,
                            () {
                          setState(() => _selectedDataTypes.remove(type));
                        },
                        smallFontSize: smallFontSize,
                      )),
                    ],
                  ),
                ],
              ),
            ),

          // Diary List
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryNavy),
                    ),
                  )
                : (_filteredDiaryEntries.isEmpty
                    ? _buildEmptyState(
                        titleFontSize: titleFontSize,
                        bodyFontSize: bodyFontSize,
                      )
                    : ListView.builder(
                        padding: EdgeInsets.all(horizontalPadding),
                        itemCount: _filteredDiaryEntries.length,
                        itemBuilder: (context, index) {
                          return _buildDiaryCard(
                            _filteredDiaryEntries[index],
                            cardPadding: cardPadding,
                            titleFontSize: titleFontSize,
                            bodyFontSize: bodyFontSize,
                            smallFontSize: smallFontSize,
                            detailIconSize: detailIconSize,
                            smallSpacing: smallSpacing,
                            mediumSpacing: mediumSpacing,
                            largeSpacing: largeSpacing,
                          );
                        },
                      )),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveFilterChip(String label, VoidCallback onRemove, {required double smallFontSize}) {
    // Recalculate screen size for this widget or get from context
    final bool isSmallScreen = MediaQuery.of(context).size.width < 360;
    final double smallSpacing = isSmallScreen ? 4.0 : 8.0;

    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 10.0 : 12.0,
          vertical: isSmallScreen ? 4.0 : 6.0
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryNavy.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primaryNavy.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: smallFontSize,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(width: smallSpacing),
          GestureDetector(
            onTap: onRemove,
            child: Icon(
              Icons.close,
              size: smallFontSize,
              color: AppColors.primaryNavy,
            ),
          ),
        ],
      ),
    );
  }
  void _showFilterBottomSheet() {
    // Get screen dimensions for bottom sheet
    final double screenHeight = MediaQuery.of(context).size.height;
    final bool isSmallScreen = MediaQuery.of(context).size.width < 360;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: screenHeight * 0.85, // Limit height on large screens
              ),
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  Container(
                    margin: EdgeInsets.only(top: isSmallScreen ? 8.0 : 12.0),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.mediumGrey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 16.0 : 20.0),

                  // Title
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 20.0 : 24.0
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.filter_list_rounded,
                            color: AppColors.primaryNavy,
                            size: isSmallScreen ? 20.0 : 24.0),
                        SizedBox(width: isSmallScreen ? 8.0 : 12.0),
                        Text(
                          'Filter Diary Entries',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 18.0 : 20.0,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 20.0 : 24.0),

                  // Time Period Filter
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 20.0 : 24.0
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Time Period',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 13.0 : 14.0,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkGrey,
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 8.0 : 12.0),
                        Wrap(
                          spacing: isSmallScreen ? 6.0 : 8.0,
                          runSpacing: isSmallScreen ? 6.0 : 8.0,
                          children: ['All', 'Today', 'This Week', 'This Month'].map((filter) {
                            final isSelected = _selectedFilter == filter;
                            return GestureDetector(
                              onTap: () {
                                setModalState(() => _selectedFilter = filter);
                                setState(() => _selectedFilter = filter);
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: isSmallScreen ? 14.0 : 16.0,
                                    vertical: isSmallScreen ? 8.0 : 10.0
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primaryNavy : AppColors.lightGrey,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  filter,
                                  style: TextStyle(
                                    fontSize: isSmallScreen ? 13.0 : 14.0,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? AppColors.white : AppColors.darkGrey,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 20.0 : 24.0),

                  // Data Type Filter
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 20.0 : 24.0
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Data Types',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 13.0 : 14.0,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkGrey,
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 8.0 : 12.0),
                        Wrap(
                          spacing: isSmallScreen ? 6.0 : 8.0,
                          runSpacing: isSmallScreen ? 6.0 : 8.0,
                          children: [
                            _buildDataTypeChip('Glucose', Icons.water_drop_rounded, AppColors.success, setModalState, isSmallScreen: isSmallScreen),
                            _buildDataTypeChip('BP', Icons.favorite_rounded, AppColors.error, setModalState, isSmallScreen: isSmallScreen),
                            _buildDataTypeChip('Weight', Icons.scale_rounded, const Color(0xFF06B6D4), setModalState, isSmallScreen: isSmallScreen),
                            _buildDataTypeChip('Diet', Icons.restaurant_rounded, AppColors.warning, setModalState, isSmallScreen: isSmallScreen),
                            _buildDataTypeChip('Medication', Icons.medication_rounded, const Color(0xFF8B5CF6), setModalState, isSmallScreen: isSmallScreen),
                            _buildDataTypeChip('Exercise', Icons.fitness_center_rounded, AppColors.primarySkyBlue, setModalState, isSmallScreen: isSmallScreen),
                            _buildDataTypeChip('Notes', Icons.notes_rounded, AppColors.darkGrey, setModalState, isSmallScreen: isSmallScreen),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 24.0 : 32.0),

                  // Apply Button
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 20.0 : 24.0
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryNavy,
                          foregroundColor: AppColors.white,
                          padding: EdgeInsets.symmetric(
                              vertical: isSmallScreen ? 14.0 : 16.0
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Apply Filters',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 15.0 : 16.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 24.0 : 32.0),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDataTypeChip(String label, IconData icon, Color color, StateSetter setModalState, {required bool isSmallScreen}) {
    final isSelected = _selectedDataTypes.contains(label);

    return GestureDetector(
      onTap: () {
        setModalState(() {
          if (isSelected) {
            _selectedDataTypes.remove(label);
          } else {
            _selectedDataTypes.add(label);
          }
        });
        setState(() {
          if (isSelected) {
            _selectedDataTypes.remove(label);
          } else {
            _selectedDataTypes.add(label);
          }
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 10.0 : 12.0,
            vertical: isSmallScreen ? 6.0 : 8.0
        ),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : AppColors.lightGrey,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: isSelected ? color : AppColors.mediumGrey,
                size: isSmallScreen ? 14.0 : 16.0),
            SizedBox(width: isSmallScreen ? 4.0 : 6.0),
            Text(
              label,
              style: TextStyle(
                fontSize: isSmallScreen ? 12.0 : 13.0,
                fontWeight: FontWeight.w600,
                color: isSelected ? color : AppColors.darkGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({required double titleFontSize, required double bodyFontSize}) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(MediaQuery.of(context).size.width < 360 ? 20.0 : 24.0),
              decoration: BoxDecoration(
                color: AppColors.lightBlue,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.book_outlined,
                size: MediaQuery.of(context).size.width < 360 ? 48.0 : 64.0,
                color: AppColors.primaryNavy,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'No Diary Entries',
              style: TextStyle(
                fontSize: titleFontSize,
                fontWeight: FontWeight.w600,
                color: AppColors.darkGrey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Start logging your health data',
              style: TextStyle(
                fontSize: bodyFontSize,
                color: AppColors.mediumGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiaryCard(
      DiaryEntry entry, {
        required double cardPadding,
        required double titleFontSize,
        required double bodyFontSize,
        required double smallFontSize,
        required double detailIconSize,
        required double smallSpacing,
        required double mediumSpacing,
        required double largeSpacing,
      }) {
    return Container(
      margin: EdgeInsets.only(bottom: largeSpacing),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _navigateToDiaryDetails(entry),
          child: Padding(
            padding: EdgeInsets.all(cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date & Time Header
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(cardPadding * 0.75),
                      decoration: BoxDecoration(
                        color: AppColors.primaryNavy.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.calendar_today_rounded,
                        color: AppColors.primaryNavy,
                        size: detailIconSize,
                      ),
                    ),
                    SizedBox(width: mediumSpacing),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatDate(entry.date),
                            style: TextStyle(
                              fontSize: bodyFontSize,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkGrey,
                            ),
                          ),
                          SizedBox(height: smallSpacing / 2),
                          Text(
                            _formatTime(entry.date),
                            style: TextStyle(
                              fontSize: smallFontSize,
                              color: AppColors.mediumGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.mediumGrey,
                      size: detailIconSize + 4,
                    ),
                  ],
                ),

                SizedBox(height: largeSpacing),
                Divider(height: 1, color: AppColors.lightGrey),
                SizedBox(height: largeSpacing),

                // Data Details
                _buildEntryDetails(
                  entry,
                  bodyFontSize: bodyFontSize,
                  smallFontSize: smallFontSize,
                  detailIconSize: detailIconSize,
                  smallSpacing: smallSpacing,
                  mediumSpacing: mediumSpacing,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEntryDetails(
      DiaryEntry entry, {
        required double bodyFontSize,
        required double smallFontSize,
        required double detailIconSize,
        required double smallSpacing,
        required double mediumSpacing,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Glucose
        if (entry.glucoseData != null) ...[
          _buildDetailRow(
            'Glucose',
            '${entry.glucoseData!.value} ${entry.glucoseData!.unit}',
            Icons.water_drop_rounded,
            AppColors.success,
            bodyFontSize: bodyFontSize,
            smallFontSize: smallFontSize,
            detailIconSize: detailIconSize,
            smallSpacing: smallSpacing,
            mediumSpacing: mediumSpacing,
          ),
          SizedBox(height: mediumSpacing),
        ],

        // Blood Pressure
        if (entry.bpData != null) ...[
          _buildDetailRow(
            'Blood Pressure',
            '${entry.bpData!.systolic}/${entry.bpData!.diastolic} mmHg | Pulse: ${entry.bpData!.pulse} bpm',
            Icons.favorite_rounded,
            AppColors.error,
            bodyFontSize: bodyFontSize,
            smallFontSize: smallFontSize,
            detailIconSize: detailIconSize,
            smallSpacing: smallSpacing,
            mediumSpacing: mediumSpacing,
          ),
          SizedBox(height: mediumSpacing),
        ],

        // Weight
        if (entry.weightData != null) ...[
          _buildDetailRow(
            'Weight',
            '${entry.weightData!.weight} ${entry.weightData!.unit}${entry.weightData!.bodyFat != null ? " | Body Fat: ${entry.weightData!.bodyFat}%" : ""}',
            Icons.scale_rounded,
            const Color(0xFF06B6D4),
            bodyFontSize: bodyFontSize,
            smallFontSize: smallFontSize,
            detailIconSize: detailIconSize,
            smallSpacing: smallSpacing,
            mediumSpacing: mediumSpacing,
          ),
          SizedBox(height: mediumSpacing),
        ],

        // Diet
        if (entry.dietData != null) ...[
          _buildDetailRow(
            'Diet',
            entry.dietData!.description,
            Icons.restaurant_rounded,
            AppColors.warning,
            isMultiline: true,
            bodyFontSize: bodyFontSize,
            smallFontSize: smallFontSize,
            detailIconSize: detailIconSize,
            smallSpacing: smallSpacing,
            mediumSpacing: mediumSpacing,
          ),
          SizedBox(height: mediumSpacing),
        ],

        // Medication
        if (entry.medicationData != null) ...[
          _buildDetailRow(
            'Medication',
            entry.medicationData!.name,
            Icons.medication_rounded,
            const Color(0xFF8B5CF6),
            bodyFontSize: bodyFontSize,
            smallFontSize: smallFontSize,
            detailIconSize: detailIconSize,
            smallSpacing: smallSpacing,
            mediumSpacing: mediumSpacing,
          ),
          SizedBox(height: mediumSpacing),
        ],

        // Exercise
        if (entry.exerciseData != null) ...[
          _buildDetailRow(
            'Exercise',
            '${entry.exerciseData!.steps} steps | ${entry.exerciseData!.time} min',
            Icons.fitness_center_rounded,
            AppColors.primarySkyBlue,
            bodyFontSize: bodyFontSize,
            smallFontSize: smallFontSize,
            detailIconSize: detailIconSize,
            smallSpacing: smallSpacing,
            mediumSpacing: mediumSpacing,
          ),
          SizedBox(height: mediumSpacing),
        ],

        // Notes
        if (entry.notes != null) ...[
          _buildDetailRow(
            'Notes',
            entry.notes!,
            Icons.notes_rounded,
            AppColors.darkGrey,
            isMultiline: true,
            bodyFontSize: bodyFontSize,
            smallFontSize: smallFontSize,
            detailIconSize: detailIconSize,
            smallSpacing: smallSpacing,
            mediumSpacing: mediumSpacing,
          ),
        ],
      ],
    );
  }

  Widget _buildDetailRow(
      String label,
      String value,
      IconData icon,
      Color color, {
        bool isMultiline = false,
        required double bodyFontSize,
        required double smallFontSize,
        required double detailIconSize,
        required double smallSpacing,
        required double mediumSpacing,
      }) {
    return Container(
      padding: EdgeInsets.all(mediumSpacing),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(mediumSpacing * 0.75),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: detailIconSize),
          ),
          SizedBox(width: mediumSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: smallFontSize,
                    fontWeight: FontWeight.w600,
                    color: color,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: smallSpacing),
                Text(
                  value,
                  maxLines: isMultiline ? 3 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: bodyFontSize,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final entryDate = DateTime(date.year, date.month, date.day);

    if (entryDate == today) {
      return 'Today';
    } else if (entryDate == yesterday) {
      return 'Yesterday';
    } else {
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    }
  }

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  void _navigateToDiaryDetails(DiaryEntry entry) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening diary entry from ${_formatDate(entry.date)}'),
        backgroundColor: AppColors.primaryNavy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

// Data Models (unchanged)
class DiaryEntry {
  final String id;
  final DateTime date;
  final GlucoseData? glucoseData;
  final BPData? bpData;
  final WeightData? weightData;
  final DietData? dietData;
  final MedicationData? medicationData;
  final ExerciseData? exerciseData;
  final String? notes;

  DiaryEntry({
    required this.id,
    required this.date,
    this.glucoseData,
    this.bpData,
    this.weightData,
    this.dietData,
    this.medicationData,
    this.exerciseData,
    this.notes,
  });
}

class GlucoseData {
  final double value;
  final String unit;

  GlucoseData({required this.value, required this.unit});
}

class BPData {
  final int systolic;
  final int diastolic;
  final int pulse;

  BPData({required this.systolic, required this.diastolic, required this.pulse});
}

class WeightData {
  final double weight;
  final String unit;
  final double? bodyFat;

  WeightData({required this.weight, required this.unit, this.bodyFat});
}

class DietData {
  final String description;

  DietData({required this.description});
}

class MedicationData {
  final String name;

  MedicationData({required this.name});
}

class ExerciseData {
  final int steps;
  final int time;

  ExerciseData({required this.steps, required this.time});
}