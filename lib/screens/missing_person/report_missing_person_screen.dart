import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../providers/missing_person_provider.dart';
import '../../utils/app_colors.dart';

class ReportMissingPersonScreen extends StatefulWidget {
  const ReportMissingPersonScreen({Key? key}) : super(key: key);

  @override
  State<ReportMissingPersonScreen> createState() => _ReportMissingPersonScreenState();
}

class _ReportMissingPersonScreenState extends State<ReportMissingPersonScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _reporterNameController = TextEditingController();
  final _reporterPhoneController = TextEditingController();
  final _reporterEmailController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  
  String _selectedGender = 'Male';
  DateTime _lastSeenDate = DateTime.now();
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  int _currentStep = 0;

  final List<String> _genders = ['Male', 'Female', 'Other'];
  
  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _reporterNameController.dispose();
    _reporterPhoneController.dispose();
    _reporterEmailController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Missing Person'),
        backgroundColor: AppColors.primaryAmber,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Stepper(
          currentStep: _currentStep,
          onStepTapped: (step) => setState(() => _currentStep = step),
          controlsBuilder: (context, details) {
            return Row(
              children: [
                if (details.stepIndex > 0)
                  TextButton(
                    onPressed: details.onStepCancel,
                    child: const Text('Back'),
                  ),
                SizedBox(width: 12.w),
                ElevatedButton(
                  onPressed: details.onStepContinue,
                  child: Text(details.stepIndex == 2 ? 'Submit' : 'Next'),
                ),
              ],
            );
          },
          steps: [
            // Step 1: Basic Information
            Step(
              title: const Text('Basic Information'),
              content: Column(
                children: [
                  // Photo Section
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: 150.w,
                      height: 150.h,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: AppColors.primaryAmber,
                          width: 2,
                        ),
                      ),
                      child: _selectedImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10.r),
                              child: Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_a_photo,
                                  size: 40.sp,
                                  color: AppColors.primaryAmber,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'Add Photo',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  
                  // Name Field
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name *',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter the person\'s name';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16.h),
                  
                  // Age and Gender Row
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _ageController,
                          decoration: const InputDecoration(
                            labelText: 'Age *',
                            prefixIcon: Icon(Icons.cake),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value?.isEmpty ?? true) {
                              return 'Please enter age';
                            }
                            final age = int.tryParse(value!);
                            if (age == null || age < 0 || age > 120) {
                              return 'Enter valid age';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedGender,
                          decoration: const InputDecoration(
                            labelText: 'Gender *',
                            prefixIcon: Icon(Icons.wc),
                          ),
                          items: _genders.map((gender) {
                            return DropdownMenuItem(
                              value: gender,
                              child: Text(gender),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedGender = value!;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  
                  // Height and Weight Row
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _heightController,
                          decoration: const InputDecoration(
                            labelText: 'Height (ft)',
                            prefixIcon: Icon(Icons.height),
                          ),
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: TextFormField(
                          controller: _weightController,
                          decoration: const InputDecoration(
                            labelText: 'Weight (kg)',
                            prefixIcon: Icon(Icons.fitness_center),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              isActive: _currentStep >= 0,
            ),
            
            // Step 2: Last Seen Information
            Step(
              title: const Text('Last Seen Information'),
              content: Column(
                children: [
                  // Location Field
                  TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      labelText: 'Last Seen Location *',
                      prefixIcon: Icon(Icons.location_on),
                      hintText: 'Enter address or landmark',
                    ),
                    maxLines: 2,
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter last seen location';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16.h),
                  
                  // Date Field
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Last Seen Date'),
                    subtitle: Text(DateFormat('MMMM dd, yyyy').format(_lastSeenDate)),
                    onTap: _selectDate,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      side: BorderSide(color: AppColors.border),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  
                  // Description Field
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description *',
                      prefixIcon: Icon(Icons.description),
                      hintText: 'Physical description, clothing, etc.',
                    ),
                    maxLines: 4,
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter a description';
                      }
                      if (value!.length < 20) {
                        return 'Please provide more detailed description';
                      }
                      return null;
                    },
                  ),
                ],
              ),
              isActive: _currentStep >= 1,
            ),
            
            // Step 3: Contact Information
            Step(
              title: const Text('Contact Information'),
              content: Column(
                children: [
                  Text(
                    'Your contact information (for authorities and people with information)',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  
                  // Reporter Name
                  TextFormField(
                    controller: _reporterNameController,
                    decoration: const InputDecoration(
                      labelText: 'Your Name *',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16.h),
                  
                  // Reporter Phone
                  TextFormField(
                    controller: _reporterPhoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number *',
                      prefixIcon: Icon(Icons.phone),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter your phone number';
                      }
                      if (value!.length < 10) {
                        return 'Please enter a valid phone number';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16.h),
                  
                  // Reporter Email
                  TextFormField(
                    controller: _reporterEmailController,
                    decoration: const InputDecoration(
                      labelText: 'Email Address *',
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter your email';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                          .hasMatch(value!)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.h),
                  
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppColors.info,
                          size: 20.sp,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            'Your information will be used to contact you about this case and will be shared with relevant authorities.',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              isActive: _currentStep >= 2,
            ),
          ],
          onStepContinue: () {
            if (_currentStep < 2) {
              if (_validateCurrentStep()) {
                setState(() {
                  _currentStep++;
                });
              }
            } else {
              _submitReport();
            }
          },
          onStepCancel: () {
            if (_currentStep > 0) {
              setState(() {
                _currentStep--;
              });
            }
          },
        ),
      ),
    );
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        if (_nameController.text.isEmpty ||
            _ageController.text.isEmpty ||
            _selectedImage == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please fill all required fields and add a photo'),
              backgroundColor: AppColors.warning,
            ),
          );
          return false;
        }
        return true;
      case 1:
        if (_locationController.text.isEmpty ||
            _descriptionController.text.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please fill all required fields'),
              backgroundColor: AppColors.warning,
            ),
          );
          return false;
        }
        return true;
      case 2:
        return _formKey.currentState?.validate() ?? false;
      default:
        return true;
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _lastSeenDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primaryAmber,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null && picked != _lastSeenDate) {
      setState(() {
        _lastSeenDate = picked;
      });
    }
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate() || _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields and add a photo'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final provider = Provider.of<MissingPersonProvider>(context, listen: false);
    
    final additionalInfo = <String, dynamic>{};
    if (_heightController.text.isNotEmpty) {
      additionalInfo['height'] = _heightController.text;
    }
    if (_weightController.text.isNotEmpty) {
      additionalInfo['weight'] = _weightController.text;
    }

    final success = await provider.reportMissingPerson(
      name: _nameController.text.trim(),
      age: int.parse(_ageController.text),
      gender: _selectedGender,
      description: _descriptionController.text.trim(),
      imageFile: _selectedImage!,
      lastSeenLocation: _locationController.text.trim(),
      lastSeenDate: _lastSeenDate,
      reporterName: _reporterNameController.text.trim(),
      reporterPhone: _reporterPhoneController.text.trim(),
      reporterEmail: _reporterEmailController.text.trim(),
      additionalInfo: additionalInfo,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Missing person report submitted successfully'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Failed to submit report'),
          backgroundColor: AppColors.emergency,
        ),
      );
    }
  }
}