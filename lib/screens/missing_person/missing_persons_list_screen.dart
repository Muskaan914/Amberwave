import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../providers/missing_person_provider.dart';
import '../../models/missing_person_model.dart';
import '../../utils/app_colors.dart';
import 'missing_person_detail_screen.dart';
import 'report_missing_person_screen.dart';

class MissingPersonsListScreen extends StatefulWidget {
  const MissingPersonsListScreen({Key? key}) : super(key: key);

  @override
  State<MissingPersonsListScreen> createState() => _MissingPersonsListScreenState();
}

class _MissingPersonsListScreenState extends State<MissingPersonsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Missing Persons'),
        backgroundColor: AppColors.primaryAmber,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ReportMissingPersonScreen(),
            ),
          );
        },
        backgroundColor: AppColors.primaryAmber,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: EdgeInsets.all(16.w),
            color: AppColors.primaryAmber,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25.r),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search by name, location, or description...',
                  border: InputBorder.none,
                  prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                ),
              ),
            ),
          ),
          
          // Filter Chips
          Container(
            height: 60.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildFilterChip('all', 'All Cases'),
                _buildFilterChip('missing', 'Missing'),
                _buildFilterChip('found', 'Found'),
                _buildFilterChip('recent', 'Recent'),
              ],
            ),
          ),
          
          // Missing Persons List
          Expanded(
            child: Consumer<MissingPersonProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (provider.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64.sp,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Error loading missing persons',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        ElevatedButton(
                          onPressed: () {
                            provider.loadMissingPersons();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                
                List<MissingPerson> filteredPersons = _getFilteredPersons(provider.missingPersons);
                
                if (filteredPersons.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64.sp,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          _searchQuery.isNotEmpty 
                              ? 'No results found for "$_searchQuery"'
                              : 'No missing persons reported yet',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (_searchQuery.isNotEmpty) ...[
                          SizedBox(height: 8.h),
                          Text(
                            'Try adjusting your search terms',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: AppColors.textLight,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }
                
                return RefreshIndicator(
                  onRefresh: () => provider.loadMissingPersons(),
                  child: ListView.builder(
                    padding: EdgeInsets.all(16.w),
                    itemCount: filteredPersons.length,
                    itemBuilder: (context, index) {
                      return _buildPersonCard(filteredPersons[index]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String filter, String label) {
    final isSelected = _selectedFilter == filter;
    return Container(
      margin: EdgeInsets.only(right: 8.w, top: 8.h, bottom: 8.h),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = filter;
          });
        },
        selectedColor: AppColors.primaryAmber.withOpacity(0.2),
        checkmarkColor: AppColors.primaryAmber,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.primaryAmber : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildPersonCard(MissingPerson person) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MissingPersonDetailScreen(person: person),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              // Person Image
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Image.network(
                  person.imageUrl,
                  width: 80.w,
                  height: 80.h,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 80.w,
                      height: 80.h,
                      color: AppColors.border,
                      child: Icon(
                        Icons.person,
                        size: 40.sp,
                        color: AppColors.textSecondary,
                      ),
                    );
                  },
                ),
              ),
              SizedBox(width: 16.w),
              
              // Person Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            person.name,
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: person.isFound 
                                ? AppColors.success.withOpacity(0.1)
                                : AppColors.warning.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            person.isFound ? 'Found' : 'Missing',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: person.isFound ? AppColors.success : AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Age ${person.age} • ${person.gender}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 14.sp,
                          color: AppColors.textLight,
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            person.lastSeenLocation,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14.sp,
                          color: AppColors.textLight,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '${_getDaysAgo(person.lastSeenDate)} days ago',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              Icon(
                Icons.arrow_forward_ios,
                size: 16.sp,
                color: AppColors.textLight,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<MissingPerson> _getFilteredPersons(List<MissingPerson> persons) {
    List<MissingPerson> filtered = persons;
    
    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((person) {
        return person.name.toLowerCase().contains(query) ||
               person.description.toLowerCase().contains(query) ||
               person.lastSeenLocation.toLowerCase().contains(query) ||
               person.tags.any((tag) => tag.toLowerCase().contains(query));
      }).toList();
    }
    
    // Apply status filter
    switch (_selectedFilter) {
      case 'missing':
        filtered = filtered.where((person) => !person.isFound).toList();
        break;
      case 'found':
        filtered = filtered.where((person) => person.isFound).toList();
        break;
      case 'recent':
        final oneWeekAgo = DateTime.now().subtract(const Duration(days: 7));
        filtered = filtered.where((person) => person.reportDate.isAfter(oneWeekAgo)).toList();
        break;
      case 'all':
      default:
        break;
    }
    
    return filtered;
  }

  int _getDaysAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    return difference.inDays;
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Options'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('All Cases'),
              leading: Radio<String>(
                value: 'all',
                groupValue: _selectedFilter,
                onChanged: (value) {
                  setState(() {
                    _selectedFilter = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
            ListTile(
              title: const Text('Missing Only'),
              leading: Radio<String>(
                value: 'missing',
                groupValue: _selectedFilter,
                onChanged: (value) {
                  setState(() {
                    _selectedFilter = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
            ListTile(
              title: const Text('Found Only'),
              leading: Radio<String>(
                value: 'found',
                groupValue: _selectedFilter,
                onChanged: (value) {
                  setState(() {
                    _selectedFilter = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
            ListTile(
              title: const Text('Recent (Last 7 days)'),
              leading: Radio<String>(
                value: 'recent',
                groupValue: _selectedFilter,
                onChanged: (value) {
                  setState(() {
                    _selectedFilter = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}