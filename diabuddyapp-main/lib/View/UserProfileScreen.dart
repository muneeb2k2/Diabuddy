import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/browser_client.dart' as http_browser;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../const/AppColors.dart';
import 'package:get/get.dart';
import '../controller/AuthController.dart';
import '../const/api_constants.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();

  // State
  Uint8List? _profileImageBytes;
  String? _profileImageName;
  String? _profileImageUrl;
  bool _isLoading = false;
  bool _hasChanges = false;
  DateTime? _selectedDate;
  String _originalUsername = '';
  final AuthController _auth = Get.find();

  // Unit toggles
  bool isHeightCm = true; // true = cm, false = ft/in
  bool isWeightKg = true; // true = kg, false = lb

  @override
  void initState() {
    super.initState();
    _loadUserProfile();

    // Update fields if AuthController changes after this screen was created
    ever(_auth.username, (_) => _loadUserProfile());
    ever(_auth.fullName, (_) => _loadUserProfile());
    ever(_auth.email, (_) => _loadUserProfile());
    ever(_auth.phone, (_) => _loadUserProfile());
    ever(_auth.dob, (_) => _loadUserProfile());
    ever(_auth.height, (_) => _loadUserProfile());
    ever(_auth.weight, (_) => _loadUserProfile());
    ever(_auth.profileImageUrl, (_) => setState(() => _profileImageUrl = _auth.profileImageUrl.value.isNotEmpty ? _auth.profileImageUrl.value : null));

    // Listen for changes
    nameController.addListener(_onFieldChanged);
    usernameController.addListener(_onFieldChanged);
    emailController.addListener(_onFieldChanged);
    phoneController.addListener(_onFieldChanged);
    dobController.addListener(_onFieldChanged);
    heightController.addListener(_onFieldChanged);
    weightController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  Future<void> _loadUserProfile() async {
    // Load existing user data from AuthController if available (fast)
    try {
      final auth = Get.find<AuthController>();

      nameController.text = auth.fullName.value.isNotEmpty ? auth.fullName.value : '';
      usernameController.text = auth.username.value.isNotEmpty
          ? auth.username.value
          : (auth.email.value.isNotEmpty ? auth.email.value.split('@')[0] : '');
      emailController.text = auth.email.value.isNotEmpty ? auth.email.value : '';
      phoneController.text = auth.phone.value.isNotEmpty ? auth.phone.value : '';

      // dob from backend expected as YYYY-MM-DD, try to parse
      if (auth.dob.value.isNotEmpty) {
        dobController.text = auth.dob.value;
        try {
          _selectedDate = DateTime.parse(auth.dob.value);
        } catch (_) {
          _selectedDate = null;
        }
      } else {
        dobController.text = '';
        _selectedDate = null;
      }

      heightController.text = auth.height.value.isNotEmpty ? auth.height.value : '';
      weightController.text = auth.weight.value.isNotEmpty ? auth.weight.value : '';
      _profileImageUrl = auth.profileImageUrl.value.isNotEmpty ? auth.profileImageUrl.value : null;
      // remember the original username (from server/auth) so update/upload endpoints use it
      _originalUsername = auth.username.value.isNotEmpty ? auth.username.value : '';
      // Debug prints to help diagnose missing username
      try {
        // ignore: avoid_print
        print('UserProfileScreen._loadUserProfile -> auth.username=${auth.username.value}, auth.fullName=${auth.fullName.value}, auth.email=${auth.email.value}');
      } catch (_) {}

      // Attempt to fetch latest user data from backend to ensure freshest data
      try {
        final uname = auth.username.value.isNotEmpty
            ? auth.username.value
            : (auth.email.value.isNotEmpty ? auth.email.value.split('@')[0] : '');
        if (uname.isNotEmpty) {
          final fetchUri = Uri.parse(ApiConstants.getUser(uname));
          final resp = await http.get(fetchUri);
          if (resp.statusCode == 200) {
            try {
              final body = jsonDecode(resp.body);
              Map<String, dynamic>? userMap;
              if (body is Map && body['user'] is Map) {
                userMap = Map<String, dynamic>.from(body['user']);
              } else if (body is Map && body.containsKey('username')) userMap = Map<String, dynamic>.from(body);

              if (userMap != null) {
                // Update AuthController and local fields
                auth.setUserFromMap(userMap);
                // Repopulate local controllers from updated auth
                nameController.text = auth.fullName.value.isNotEmpty ? auth.fullName.value : '';
                usernameController.text = auth.username.value.isNotEmpty
                    ? auth.username.value
                    : (auth.email.value.isNotEmpty ? auth.email.value.split('@')[0] : '');
                emailController.text = auth.email.value.isNotEmpty ? auth.email.value : '';
                phoneController.text = auth.phone.value.isNotEmpty ? auth.phone.value : '';
                dobController.text = auth.dob.value.isNotEmpty ? auth.dob.value : '';
                heightController.text = auth.height.value.isNotEmpty ? auth.height.value : '';
                weightController.text = auth.weight.value.isNotEmpty ? auth.weight.value : '';
                _profileImageUrl = auth.profileImageUrl.value.isNotEmpty ? auth.profileImageUrl.value : null;
                // Update our remembered original username to the new one returned by server
                _originalUsername = auth.username.value.isNotEmpty ? auth.username.value : _originalUsername;
              }
            } catch (_) {}
          }
        }
      } catch (_) {}
    } catch (e) {
      // Fallback to empty/defaults if AuthController not available
      nameController.text = '';
      usernameController.text = '';
      emailController.text = '';
      phoneController.text = '';
      dobController.text = '';
      _selectedDate = null;
      heightController.text = '';
      weightController.text = '';
      _profileImageUrl = null;
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryNavy,
              onPrimary: AppColors.white,
              onSurface: AppColors.darkGrey,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        dobController.text =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day
            .toString().padLeft(2, '0')}';
        _hasChanges = true;
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _profileImageBytes = bytes;
          _profileImageName = pickedFile.name;
          _hasChanges = true;
        });
      }
    } catch (e) {
      print('Failed to pick image: $e');
      _showErrorSnackBar('Failed to pick image: $e');
    }
  }

  void _showImageSourceDialog() {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final scaleFactor = screenWidth / 375;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: EdgeInsets.only(top: screenWidth * 0.03),
                  width: screenWidth * 0.1,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.mediumGrey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(height: screenWidth * 0.05),
                Text(
                  'Choose Photo Source',
                  style: TextStyle(
                    fontSize: (18 * scaleFactor).clamp(16.0, 20.0),
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkGrey,
                  ),
                ),
                SizedBox(height: screenWidth * 0.05),
                ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(screenWidth * 0.025),
                    decoration: BoxDecoration(
                      color: AppColors.primaryNavy.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.camera_alt_rounded,
                      color: AppColors.primaryNavy,
                      size: (24 * scaleFactor).clamp(20.0, 28.0),
                    ),
                  ),
                  title: Text(
                    'Camera',
                    style: TextStyle(
                      fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(screenWidth * 0.025),
                    decoration: BoxDecoration(
                      color: AppColors.primarySkyBlue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.photo_library_rounded,
                      color: AppColors.primaryNavy,
                      size: (24 * scaleFactor).clamp(20.0, 28.0),
                    ),
                  ),
                  title: Text(
                    'Gallery',
                    style: TextStyle(
                      fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                if (_profileImageBytes != null || _profileImageUrl != null)
                  ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(screenWidth * 0.025),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.delete_rounded,
                        color: AppColors.error,
                        size: (24 * scaleFactor).clamp(20.0, 28.0),
                      ),
                    ),
                    title: Text(
                      'Remove Photo',
                      style: TextStyle(
                        fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                        fontWeight: FontWeight.w500,
                        color: AppColors.error,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _profileImageBytes = null;
                        _profileImageName = null;
                        _profileImageUrl = null;
                        _hasChanges = true;
                      });
                    },
                  ),
                SizedBox(height: screenWidth * 0.05),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      await Future.delayed(const Duration(seconds: 1));

      final profileData = {
        'name': nameController.text,
        'username': usernameController.text,
        'email': emailController.text,
        'phone': phoneController.text,
        'dateOfBirth': dobController.text,
        'height': heightController.text,
        'heightUnit': isHeightCm ? 'cm' : 'ft/in',
        'weight': weightController.text,
        'weightUnit': isWeightKg ? 'kg' : 'lb',
        'hasImage': _profileImageBytes != null,
      };

      print('Saving profile: $profileData');

      // If user picked a new image, upload it first
      if (_profileImageBytes != null) {
        final uploaded = await _uploadProfileImage();
        if (!uploaded) {
          if (mounted) setState(() => _isLoading = false);
          return;
        }
      }

      // Now send the profile update to backend
      try {
        final auth = Get.find<AuthController>();
        // Use the original username for the endpoint URL (the current username in DB)
        final uname = _originalUsername.isNotEmpty
          ? _originalUsername
          : (auth.username.value.isNotEmpty ? auth.username.value : (auth.email.value.isNotEmpty ? auth.email.value.split('@')[0] : ''));

        if (uname.isEmpty) {
          if (mounted) _showErrorSnackBar('Cannot determine username for profile update.');
          if (mounted) setState(() => _isLoading = false);
          return;
        }

        final updateUri = Uri.parse(ApiConstants.updateUser(uname));

        final updatePayload = {
          'username': usernameController.text,
          'fullname': nameController.text,
          'father_name': auth.fatherName.value.isNotEmpty ? auth.fatherName.value : '',
          'dob': dobController.text,
          'weight': weightController.text,
          'height': heightController.text,
          'phone_num': phoneController.text,
          'email': emailController.text,
        };

        // send JSON body
        final updateResp = await http.post(
          updateUri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(updatePayload),
        );

        if (updateResp.statusCode == 200 || updateResp.statusCode == 201) {
          try {
            final body = jsonDecode(updateResp.body);
            if (body is Map && body['user'] is Map) {
              final userMap = Map<String, dynamic>.from(body['user']);
              // update AuthController with returned user
              try {
                final auth = Get.find<AuthController>();
                auth.setUserFromMap(userMap);
                // server accepted update; set original username to new username returned by server
                _originalUsername = auth.username.value.isNotEmpty ? auth.username.value : _originalUsername;
              } catch (_) {}
            }
          } catch (_) {}
        } else {
          String message = 'Profile update failed';
          try {
            final body = jsonDecode(updateResp.body);
            if (body is Map && body['detail'] != null) {
              message = body['detail'].toString();
            } else if (body is Map && body['error'] != null) message = body['error'].toString();
          } catch (_) {}
          if (mounted) _showErrorSnackBar(message);
          if (mounted) setState(() => _isLoading = false);
          return;
        }
      } catch (e) {
        if (mounted) _showErrorSnackBar('Failed to update profile: $e');
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      if (mounted) {
        setState(() {
          _hasChanges = false;
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      if (mounted) _showErrorSnackBar('Failed to save profile: $e');
    }
  }

  /// Upload picked image bytes to backend and update AuthController on success.
  Future<bool> _uploadProfileImage() async {
    try {
        final auth = Get.find<AuthController>();
        // use original username (the one that exists on the server) for upload URL
        String username = _originalUsername.isNotEmpty
          ? _originalUsername
          : (auth.username.value.isNotEmpty ? auth.username.value : (auth.email.value.isNotEmpty ? auth.email.value.split('@')[0] : ''));

      if (username.isEmpty) {
        _showErrorSnackBar('Cannot determine username for image upload.');
        return false;
      }

      final uri = Uri.parse(ApiConstants.uploadUserImage(username));

      final request = http.MultipartRequest('POST', uri);

      // Attach file bytes
      if (_profileImageBytes != null) {
        request.files.add(http.MultipartFile.fromBytes(
          'image',
          _profileImageBytes!,
          filename: _profileImageName ?? 'profile.jpg',
        ));
      } else {
        _showErrorSnackBar('No image selected');
        return false;
      }

      // Send request using a web-friendly client when running on web
      http.Client client = kIsWeb ? http_browser.BrowserClient() : http.Client();
      try {
        final streamedResponse = await client.send(request);
        final respStr = await streamedResponse.stream.bytesToString();

          if (streamedResponse.statusCode == 201 || streamedResponse.statusCode == 200) {
          final data = jsonDecode(respStr) as Map<String, dynamic>;
          final imageUrl = (data['image_url'] ?? data['imageUrl'] ?? '').toString();
          if (imageUrl.isNotEmpty) {
            print('Uploaded image URL: $imageUrl');
            // cache-bust the image URL so UI updates immediately
            final ts = DateTime.now().millisecondsSinceEpoch;
            final imageUrlTs = imageUrl.contains('?') ? '$imageUrl&t=$ts' : '$imageUrl?t=$ts';
            // update auth controller and local state
            auth.profileImageUrl.value = imageUrlTs;
            print('AuthController.profileImageUrl updated');
            if (mounted) {
              setState(() {
                _profileImageUrl = imageUrlTs;
                _profileImageBytes = null; // clear local bytes after upload
                _profileImageName = null;
              });
            } else {
              // widget gone; just clear local bytes in case other code relies on them
              _profileImageBytes = null;
              _profileImageName = null;
            }
            return true;
          } else {
            if (mounted) _showErrorSnackBar('Upload succeeded but server did not return image URL');
            return false;
          }
        } else {
          String message = 'Image upload failed';
          try {
            final err = jsonDecode(respStr);
            if (err is Map && err.containsKey('detail')) message = err['detail'].toString();
          } catch (_) {}
          if (mounted) _showErrorSnackBar(message);
          return false;
        }
      } finally {
        client.close();
      }
      } catch (e) {
        if (mounted) _showErrorSnackBar('Image upload error: $e');
        return false;
      }
  }

  void _cancelChanges() {
    if (_hasChanges) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          final screenWidth = MediaQuery
              .of(context)
              .size
              .width;
          final scaleFactor = screenWidth / 375;

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              'Discard Changes?',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.darkGrey,
                fontSize: (18 * scaleFactor).clamp(16.0, 20.0),
              ),
            ),
            content: Text(
              'You have unsaved changes. Are you sure you want to discard them?',
              style: TextStyle(
                color: AppColors.mediumGrey,
                fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Keep Editing',
                  style: TextStyle(
                    color: AppColors.mediumGrey,
                    fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: Text(
                  'Discard',
                  style: TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                    fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                  ),
                ),
              ),
            ],
          );
        },
      );
    } else {
      Navigator.pop(context);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    dobController.dispose();
    heightController.dispose();
    weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions for responsive design
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final screenHeight = MediaQuery
        .of(context)
        .size
        .height;
    final scaleFactor = screenWidth / 375;

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryNavy,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: _cancelChanges,
        ),
        title: Text(
          'Edit Profile',
          style: TextStyle(
            color: AppColors.white,
            // Responsive app bar title font size
            fontSize: (20 * scaleFactor).clamp(18.0, 22.0),
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              // Responsive list padding
              padding: EdgeInsets.all(screenWidth * 0.05),
              children: [
                // Profile Photo Section
                _buildProfilePhotoSection(screenWidth, scaleFactor),

                SizedBox(height: screenHeight * 0.04),

                // Personal Information
                _buildSectionTitle(context, 'Personal Information'),
                SizedBox(height: screenHeight * 0.02),
                _buildNameField(context),
                SizedBox(height: screenHeight * 0.02),
                _buildUsernameField(context),
                SizedBox(height: screenHeight * 0.02),
                _buildEmailField(context),
                SizedBox(height: screenHeight * 0.02),
                _buildPhoneField(context),
                SizedBox(height: screenHeight * 0.02),
                _buildDateOfBirthField(context),

                SizedBox(height: screenHeight * 0.04),

                // Body Measurements
                _buildSectionTitle(context, 'Body Measurements'),
                SizedBox(height: screenHeight * 0.02),
                _buildHeightField(context),
                SizedBox(height: screenHeight * 0.02),
                _buildWeightField(context),

                SizedBox(height: screenHeight * 0.12),
                // Space for bottom buttons
              ],
            ),
          ),

          // Bottom Buttons
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomButtons(context),
          ),

          // Loading Overlay
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryNavy),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfilePhotoSection(double screenWidth, double scaleFactor) {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryNavy.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  key: ValueKey(_profileImageUrl ?? ''),
                  // Responsive avatar radius
                  radius: (70 * scaleFactor).clamp(55.0, 85.0),
                  backgroundColor: AppColors.lightBlue,
                    backgroundImage: _profileImageBytes != null
                      ? MemoryImage(_profileImageBytes!)
                      : (_profileImageUrl != null ? NetworkImage(_profileImageUrl!) : null),
                    child: _profileImageBytes == null && _profileImageUrl == null
                      ? Icon(
                    Icons.person_rounded,
                    // Responsive icon size
                    size: (70 * scaleFactor).clamp(55.0, 85.0),
                    color: AppColors.primaryNavy,
                  )
                      : null,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _showImageSourceDialog,
                  child: Container(
                    // Responsive camera button padding
                    padding: EdgeInsets.all(screenWidth * 0.03),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.white,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryNavy.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.camera_alt_rounded,
                      color: AppColors.white,
                      // Responsive camera icon size
                      size: (20 * scaleFactor).clamp(18.0, 24.0),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: screenWidth * 0.04),
          Text(
            'Tap to change photo',
            style: TextStyle(
              // Responsive subtitle font size
              fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
              color: AppColors.mediumGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final scaleFactor = screenWidth / 375;

    return Text(
      title,
      style: TextStyle(
        // Responsive section title font size
        fontSize: (18 * scaleFactor).clamp(16.0, 20.0),
        fontWeight: FontWeight.bold,
        color: AppColors.primaryNavy,
      ),
    );
  }

  Widget _buildNameField(BuildContext context) {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final scaleFactor = screenWidth / 375;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: nameController,
        style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
        decoration: InputDecoration(
          labelText: 'Full Name',
          labelStyle: TextStyle(
            color: AppColors.mediumGrey,
            fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
          ),
          prefixIcon: Icon(
            Icons.person_outline_rounded,
            color: AppColors.primaryNavy,
            size: (24 * scaleFactor).clamp(20.0, 28.0),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
                color: AppColors.primaryNavy, width: 2),
          ),
          filled: true,
          fillColor: AppColors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: screenWidth * 0.04,
          ),
        ),
        validator: (value) {
          if (value == null || value
              .trim()
              .isEmpty) {
            return 'Please enter your name';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildUsernameField(BuildContext context) {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final scaleFactor = screenWidth / 375;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: usernameController,
        style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
        decoration: InputDecoration(
          labelText: 'Username',
          labelStyle: TextStyle(
            color: AppColors.mediumGrey,
            fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
          ),
          prefixIcon: Icon(
            Icons.alternate_email_rounded,
            color: AppColors.primaryNavy,
            size: (24 * scaleFactor).clamp(20.0, 28.0),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
                color: AppColors.primaryNavy, width: 2),
          ),
          filled: true,
          fillColor: AppColors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: screenWidth * 0.04,
          ),
        ),
        validator: (value) {
          if (value == null || value
              .trim()
              .isEmpty) {
            return 'Please enter a username';
          }
          if (value.contains(' ')) {
            return 'Username cannot contain spaces';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildEmailField(BuildContext context) {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final scaleFactor = screenWidth / 375;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: emailController,
        keyboardType: TextInputType.emailAddress,
        style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
        decoration: InputDecoration(
          labelText: 'Email',
          labelStyle: TextStyle(
            color: AppColors.mediumGrey,
            fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
          ),
          prefixIcon: Icon(
            Icons.email_outlined,
            color: AppColors.primaryNavy,
            size: (24 * scaleFactor).clamp(20.0, 28.0),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
                color: AppColors.primaryNavy, width: 2),
          ),
          filled: true,
          fillColor: AppColors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: screenWidth * 0.04,
          ),
        ),
        validator: (value) {
          if (value == null || value
              .trim()
              .isEmpty) {
            return 'Please enter your email';
          }
          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
            return 'Please enter a valid email';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildPhoneField(BuildContext context) {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final scaleFactor = screenWidth / 375;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: phoneController,
        keyboardType: TextInputType.phone,
        style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
        decoration: InputDecoration(
          labelText: 'Phone Number',
          labelStyle: TextStyle(
            color: AppColors.mediumGrey,
            fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
          ),
          prefixIcon: Icon(
            Icons.phone_outlined,
            color: AppColors.primaryNavy,
            size: (24 * scaleFactor).clamp(20.0, 28.0),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
                color: AppColors.primaryNavy, width: 2),
          ),
          filled: true,
          fillColor: AppColors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: screenWidth * 0.04,
          ),
        ),
        validator: (value) {
          if (value == null || value
              .trim()
              .isEmpty) {
            return 'Please enter your phone number';
          }
          if (value.length < 10) {
            return 'Please enter a valid phone number';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDateOfBirthField(BuildContext context) {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final scaleFactor = screenWidth / 375;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: dobController,
        readOnly: true,
        onTap: _selectDate,
        style: TextStyle(fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
        decoration: InputDecoration(
          labelText: 'Date of Birth',
          labelStyle: TextStyle(
            color: AppColors.mediumGrey,
            fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
          ),
          prefixIcon: Icon(
            Icons.cake_outlined,
            color: AppColors.primaryNavy,
            size: (24 * scaleFactor).clamp(20.0, 28.0),
          ),
          suffixIcon: Icon(
            Icons.calendar_today_rounded,
            color: AppColors.mediumGrey,
            size: (20 * scaleFactor).clamp(18.0, 24.0),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
                color: AppColors.primaryNavy, width: 2),
          ),
          filled: true,
          fillColor: AppColors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: screenWidth * 0.04,
          ),
        ),
        validator: (value) {
          if (value == null || value
              .trim()
              .isEmpty) {
            return 'Please select your date of birth';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildHeightField(BuildContext context) {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final scaleFactor = screenWidth / 375;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(screenWidth * 0.04),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.height_rounded,
                color: AppColors.primaryNavy,
                size: (24 * scaleFactor).clamp(20.0, 28.0),
              ),
              SizedBox(width: screenWidth * 0.03),
              Text(
                'Height',
                style: TextStyle(
                  fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkGrey,
                ),
              ),
            ],
          ),
          SizedBox(height: screenWidth * 0.04),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: heightController,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true),
                  style: TextStyle(
                      fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
                  decoration: InputDecoration(
                    hintText: 'Enter height',
                    hintStyle: TextStyle(
                      color: AppColors.mediumGrey,
                      fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                    ),
                    filled: true,
                    fillColor: AppColors.lightGrey,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                          color: AppColors.primarySkyBlue, width: 2),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.04,
                      vertical: screenWidth * 0.03,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value
                        .trim()
                        .isEmpty) {
                      return 'Enter height';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Invalid number';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(width: screenWidth * 0.03),
              _buildUnitToggle(
                context,
                value: isHeightCm,
                label1: 'cm',
                label2: 'ft/in',
                onToggle: (val) => setState(() => isHeightCm = val),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeightField(BuildContext context) {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final scaleFactor = screenWidth / 375;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(screenWidth * 0.04),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.scale_rounded,
                color: AppColors.primaryNavy,
                size: (24 * scaleFactor).clamp(20.0, 28.0),
              ),
              SizedBox(width: screenWidth * 0.03),
              Text(
                'Weight',
                style: TextStyle(
                  fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkGrey,
                ),
              ),
            ],
          ),
          SizedBox(height: screenWidth * 0.04),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true),
                  style: TextStyle(
                      fontSize: (16 * scaleFactor).clamp(14.0, 18.0)),
                  decoration: InputDecoration(
                    hintText: 'Enter weight',
                    hintStyle: TextStyle(
                      color: AppColors.mediumGrey,
                      fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
                    ),
                    filled: true,
                    fillColor: AppColors.lightGrey,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                          color: AppColors.primarySkyBlue, width: 2),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.04,
                      vertical: screenWidth * 0.03,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value
                        .trim()
                        .isEmpty) {
                      return 'Enter weight';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Invalid number';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(width: screenWidth * 0.03),
              _buildUnitToggle(
                context,
                value: isWeightKg,
                label1: 'kg',
                label2: 'lb',
                onToggle: (val) => setState(() => isWeightKg = val),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUnitToggle(BuildContext context, {
    required bool value,
    required String label1,
    required String label2,
    required Function(bool) onToggle,
  }) {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final scaleFactor = screenWidth / 375;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleButton(context, label1, value, () => onToggle(true)),
          _buildToggleButton(context, label2, !value, () => onToggle(false)),
        ],
      ),
    );
  }

  Widget _buildToggleButton(BuildContext context, String label, bool isSelected,
      VoidCallback onTap) {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final scaleFactor = screenWidth / 375;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenWidth * 0.025,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryNavy : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.white : AppColors.darkGrey,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: (14 * scaleFactor).clamp(12.0, 16.0),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    final screenWidth = MediaQuery
        .of(context)
        .size
        .width;
    final screenHeight = MediaQuery
        .of(context)
        .size
        .height;
    final scaleFactor = screenWidth / 375;

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.05),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isLoading ? null : _cancelChanges,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                  side: BorderSide(
                    color: _isLoading
                        ? AppColors.mediumGrey.withOpacity(0.3)
                        : AppColors.mediumGrey,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                    fontWeight: FontWeight.w600,
                    color: _isLoading
                        ? AppColors.mediumGrey.withOpacity(0.5)
                        : AppColors.darkGrey,
                  ),
                ),
              ),
            ),
            SizedBox(width: screenWidth * 0.04),
            Expanded(
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isLoading ? AppColors.mediumGrey : AppColors
                      .primaryNavy,
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: _isLoading ? 0 : 2,
                ),
                child: _isLoading
                    ? SizedBox(
                  height: (20 * scaleFactor).clamp(18.0, 22.0),
                  width: (20 * scaleFactor).clamp(18.0, 22.0),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                  ),
                )
                    : Text(
                  'Save',
                  style: TextStyle(
                    fontSize: (16 * scaleFactor).clamp(14.0, 18.0),
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}