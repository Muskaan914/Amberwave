import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../models/missing_person_model.dart';
import '../../providers/missing_person_provider.dart';
import '../../utils/app_colors.dart';
import '../../services/qr_service.dart';
import '../../services/poster_service.dart';

class MissingPersonDetailScreen extends StatelessWidget {
  final MissingPerson person;

  const MissingPersonDetailScreen({Key? key, required this.person}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(person.name),
        backgroundColor: AppColors.primaryAmber,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _sharePersonInfo(context),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(context, value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'qr',
                child: Row(
                  children: [
                    Icon(Icons.qr_code),
                    SizedBox(width: 8),
                    Text('Generate QR Code'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'poster',
                child: Row(
                  children: [
                    Icon(Icons.picture_as_pdf),
                    SizedBox(width: 8),
                    Text('Generate Poster'),
                  ],
                ),
              ),
              if (!person.isFound)
                const PopupMenuItem(
                  value: 'found',
                  child: Row(
                    children: [
                      Icon(Icons.check_circle),
                      SizedBox(width: 8),
                      Text('Mark as Found'),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner
            if (person.isFound)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.w),
                color: AppColors.success,
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 8.w),
                    Text(
                      'This person has been found!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                      ),
                    ),
                  ],
                ),
              ),
            
            // Image Section
            Container(
              width: double.infinity,
              height: 300.h,
              decoration: BoxDecoration(
                color: AppColors.border,
              ),
              child: Image.network(
                person.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppColors.background,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person,
                          size: 80.sp,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Image not available',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and Status
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          person.name,
                          style: TextStyle(
                            fontSize: 28.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: person.isFound 
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.warning.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: person.isFound ? AppColors.success : AppColors.warning,
                          ),
                        ),
                        child: Text(
                          person.isFound ? 'Found' : 'Missing',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: person.isFound ? AppColors.success : AppColors.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 20.h),
                  
                  // Basic Information Card
                  _buildInfoCard(
                    'Basic Information',
                    [
                      _buildInfoRow('Age', '${person.age} years old'),
                      _buildInfoRow('Gender', person.gender),
                      if (person.additionalInfo['height'] != null)
                        _buildInfoRow('Height', person.additionalInfo['height']),
                      if (person.additionalInfo['weight'] != null)
                        _buildInfoRow('Weight', '${person.additionalInfo['weight']} kg'),
                    ],
                  ),
                  
                  SizedBox(height: 16.h),
                  
                  // Last Seen Information Card
                  _buildInfoCard(
                    'Last Seen Information',
                    [
                      _buildInfoRow('Location', person.lastSeenLocation),
                      _buildInfoRow('Date', DateFormat('MMMM dd, yyyy').format(person.lastSeenDate)),
                      _buildInfoRow('Days Ago', '${DateTime.now().difference(person.lastSeenDate).inDays} days'),
                    ],
                  ),
                  
                  SizedBox(height: 16.h),
                  
                  // Description Card
                  _buildDescriptionCard(),
                  
                  if (person.isFound && person.foundDetails != null) ...[
                    SizedBox(height: 16.h),
                    _buildFoundCard(),
                  ],
                  
                  SizedBox(height: 16.h),
                  
                  // Contact Information Card
                  _buildContactCard(),
                  
                  SizedBox(height: 16.h),
                  
                  // Report Information Card
                  _buildReportInfoCard(),
                  
                  SizedBox(height: 30.h),
                  
                  // Action Buttons
                  _buildActionButtons(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.w,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              person.description,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoundCard() {
    return Card(
      color: AppColors.success.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: AppColors.success.withOpacity(0.3)),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, color: AppColors.success),
                SizedBox(width: 8.w),
                Text(
                  'Found Information',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            if (person.foundDate != null)
              Text(
                'Found on: ${DateFormat('MMMM dd, yyyy').format(person.foundDate!)}',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            if (person.foundDetails != null) ...[
              SizedBox(height: 8.h),
              Text(
                person.foundDetails!,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textPrimary,
                  height: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Contact Information',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        person.reporterName,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        person.reporterEmail,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      onPressed: () => _makePhoneCall(person.reporterPhone),
                      icon: const Icon(Icons.phone),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primaryAmber.withOpacity(0.1),
                        foregroundColor: AppColors.primaryAmber,
                      ),
                    ),
                    Text(
                      'Call',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportInfoCard() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Report Information',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            _buildInfoRow('Case ID', person.id),
            _buildInfoRow('Reported Date', DateFormat('MMMM dd, yyyy').format(person.reportDate)),
            _buildInfoRow('Days Since Report', '${DateTime.now().difference(person.reportDate).inDays} days'),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!person.isFound) ...[
          ElevatedButton.icon(
            onPressed: () => _showFoundDialog(context),
            icon: const Icon(Icons.check_circle),
            label: const Text('Mark as Found'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              padding: EdgeInsets.symmetric(vertical: 16.h),
            ),
          ),
          SizedBox(height: 12.h),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showQRCode(context),
                icon: const Icon(Icons.qr_code),
                label: const Text('QR Code'),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _generatePoster(context),
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Poster'),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        OutlinedButton.icon(
          onPressed: () => _sharePersonInfo(context),
          icon: const Icon(Icons.share),
          label: const Text('Share Information'),
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 12.h),
          ),
        ),
      ],
    );
  }

  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'qr':
        _showQRCode(context);
        break;
      case 'poster':
        _generatePoster(context);
        break;
      case 'found':
        _showFoundDialog(context);
        break;
    }
  }

  void _showQRCode(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('QR Code'),
        content: SingleChildScrollView(
          child: QRService.generateQRCodeWidget(person),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _generatePoster(BuildContext context) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Generating poster...')),
      );
      
      // For demo purposes - in real app, you'd download image and generate PDF
      await PosterService.generateMissingPersonPoster(person, null);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Poster generated successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to generate poster'),
          backgroundColor: AppColors.emergency,
        ),
      );
    }
  }

  void _showFoundDialog(BuildContext context) {
    final TextEditingController detailsController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Found'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Please provide details about how ${person.name} was found:',
              style: TextStyle(fontSize: 14.sp),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: detailsController,
              decoration: const InputDecoration(
                hintText: 'Found safe at home, reunited with family...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final provider = Provider.of<MissingPersonProvider>(context, listen: false);
              final success = await provider.markAsFound(
                person.id,
                detailsController.text.trim(),
              );
              
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Marked as found successfully!'),
                    backgroundColor: AppColors.success,
                  ),
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Mark as Found'),
          ),
        ],
      ),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  void _sharePersonInfo(BuildContext context) {
    final String shareText = '''
MISSING PERSON ALERT
${person.name} (${person.age} years old)
Last seen: ${person.lastSeenLocation}
Date: ${DateFormat('MMMM dd, yyyy').format(person.lastSeenDate)}

Description: ${person.description}

Contact: ${person.reporterPhone}
If you have any information, please contact immediately.
''';
    
    // In real app, you'd use share_plus package
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sharing functionality would be implemented here')),
    );
  }
}