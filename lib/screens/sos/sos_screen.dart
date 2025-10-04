import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/auth_provider.dart';
import '../../providers/missing_person_provider.dart';
import '../../utils/app_colors.dart';

class SOSScreen extends StatefulWidget {
  const SOSScreen({Key? key}) : super(key: key);

  @override
  State<SOSScreen> createState() => _SOSScreenState();
}

class _SOSScreenState extends State<SOSScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  final TextEditingController _messageController = TextEditingController();
  bool _isEmergencyMode = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency SOS'),
        backgroundColor: AppColors.emergency,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.emergency,
              AppColors.emergency.withOpacity(0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              children: [
                // Emergency Info
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.warning,
                        size: 40.sp,
                        color: Colors.white,
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'Emergency SOS',
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Press and hold the SOS button to send your location to emergency contacts and authorities',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.white.withOpacity(0.9),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // SOS Button
                        AnimatedBuilder(
                          animation: _pulseAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _isEmergencyMode ? _pulseAnimation.value : 1.0,
                              child: GestureDetector(
                                onLongPress: _activateEmergency,
                                onLongPressEnd: (_) => _deactivateEmergency(),
                                child: Container(
                                  width: 200.w,
                                  height: 200.h,
                                  decoration: BoxDecoration(
                                    color: _isEmergencyMode 
                                        ? Colors.red.shade700
                                        : Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 4,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.emergency,
                                        size: 60.sp,
                                        color: _isEmergencyMode 
                                            ? Colors.white 
                                            : AppColors.emergency,
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        'SOS',
                                        style: TextStyle(
                                          fontSize: 24.sp,
                                          fontWeight: FontWeight.bold,
                                          color: _isEmergencyMode 
                                              ? Colors.white 
                                              : AppColors.emergency,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        
                        SizedBox(height: 30.h),
                        
                        Text(
                          _isEmergencyMode 
                              ? 'Hold to activate emergency alert!'
                              : 'Hold down to activate SOS',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        
                        if (!_isEmergencyMode) ...[
                          SizedBox(height: 40.h),
                          
                          // Quick Message Input
                          Container(
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Quick Message (Optional)',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                TextField(
                                  controller: _messageController,
                                  maxLines: 2,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    hintText: 'Add a message to your emergency alert...',
                                    hintStyle: TextStyle(
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8.r),
                                      borderSide: BorderSide(
                                        color: Colors.white.withOpacity(0.3),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8.r),
                                      borderSide: BorderSide(
                                        color: Colors.white.withOpacity(0.3),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8.r),
                                      borderSide: const BorderSide(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                
                // Quick Actions
                if (!_isEmergencyMode) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickActionButton(
                          'Call Police',
                          Icons.local_police,
                          () => _makeEmergencyCall('tel:100'),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildQuickActionButton(
                          'Call Ambulance',
                          Icons.local_hospital,
                          () => _makeEmergencyCall('tel:108'),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickActionButton(
                          'Fire Service',
                          Icons.local_fire_department,
                          () => _makeEmergencyCall('tel:101'),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildQuickActionButton(
                          'Women Helpline',
                          Icons.support_agent,
                          () => _makeEmergencyCall('tel:1091'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18.sp,
              color: Colors.white,
            ),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _activateEmergency() {
    setState(() {
      _isEmergencyMode = true;
    });
    
    // Haptic feedback
    // HapticFeedback.heavyImpact();
    
    // Start countdown or trigger emergency after delay
    Future.delayed(const Duration(seconds: 3), () {
      if (_isEmergencyMode) {
        _sendEmergencyAlert();
      }
    });
  }

  void _deactivateEmergency() {
    setState(() {
      _isEmergencyMode = false;
    });
  }

  Future<void> _sendEmergencyAlert() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final missingPersonProvider = Provider.of<MissingPersonProvider>(context, listen: false);
    
    if (!authProvider.isAuthenticated) return;
    
    // Get user profile
    final userProfile = await authProvider.getUserProfile();
    if (userProfile == null) return;
    
    final success = await missingPersonProvider.sendSOSAlert(
      userId: authProvider.user!.uid,
      userName: userProfile['name'] ?? 'Unknown User',
      userPhone: userProfile['phone'] ?? '',
      message: _messageController.text.trim().isEmpty 
          ? null 
          : _messageController.text.trim(),
      emergencyContacts: List<String>.from(userProfile['emergencyContacts'] ?? []),
    );
    
    if (success && mounted) {
      _deactivateEmergency();
      _showSuccessDialog();
    } else if (mounted) {
      _deactivateEmergency();
      _showErrorDialog();
    }
  }

  Future<void> _makeEmergencyCall(String phoneUrl) async {
    try {
      final Uri uri = Uri.parse(phoneUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        _showCallErrorDialog();
      }
    } catch (e) {
      _showCallErrorDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success),
            SizedBox(width: 8.w),
            const Text('SOS Alert Sent'),
          ],
        ),
        content: const Text(
          'Your emergency alert has been sent successfully. Help is on the way!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error, color: AppColors.emergency),
            SizedBox(width: 8.w),
            const Text('Alert Failed'),
          ],
        ),
        content: const Text(
          'Failed to send emergency alert. Please try calling emergency services directly.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _makeEmergencyCall('tel:100');
            },
            child: const Text('Call Police'),
          ),
        ],
      ),
    );
  }

  void _showCallErrorDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Unable to make phone call'),
        backgroundColor: AppColors.emergency,
      ),
    );
  }
}