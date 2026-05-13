import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/employee_model.dart';
import '../../services/database_service.dart';

class EmployeeProfileScreen extends StatefulWidget {
  final Employee employee;

  const EmployeeProfileScreen({super.key, required this.employee});

  @override
  State<EmployeeProfileScreen> createState() => _EmployeeProfileScreenState();
}

class _EmployeeProfileScreenState extends State<EmployeeProfileScreen> {
  final DatabaseService _dbService = DatabaseService();
  late Employee _employee;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _employee = widget.employee;
  }

  Future<void> _updateProfileImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
      );

      if (pickedFile != null) {
        setState(() => _isUploading = true);

        // Correct cross-platform byte reading
        final bytes = await pickedFile.readAsBytes();
        final fileName =
            'profile_${_employee.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';

        final imageUrl = await _dbService.uploadEmployeeImage(bytes, fileName);

        if (imageUrl != null) {
          final updatedEmp = Employee(
            id: _employee.id,
            name: _employee.name,
            jobTitle: _employee.jobTitle,
            skillLevel: _employee.skillLevel,
            isDriver: _employee.isDriver,
            isActive: _employee.isActive,
            hasSafetyCourse: _employee.hasSafetyCourse,
            imageUrl: imageUrl,
            skillRatings: _employee.skillRatings,
          );

          await _dbService.updateEmployee(updatedEmp);

          if (mounted) {
            setState(() {
              _employee = updatedEmp;
              _isUploading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم تحديث الصورة بنجاح'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Error updating profile image: $e');
      if (mounted) {
        setState(() => _isUploading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحديث الصورة: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color brandColor = Color(0xFF1A3958);

    return Scaffold(
      appBar: AppBar(
        title: Text('ملف الموظف: ${_employee.name}'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // صورة الموظف التفاعلية
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  GestureDetector(
                    onTap: _isUploading ? null : _updateProfileImage,
                    child: CircleAvatar(
                      radius: 70,
                      backgroundColor: brandColor.withValues(alpha: 0.1),
                      backgroundImage:
                          _employee.imageUrl != null &&
                              _employee.imageUrl!.isNotEmpty
                          ? NetworkImage(_employee.imageUrl!)
                          : null,
                      child:
                          (_employee.imageUrl == null ||
                              _employee.imageUrl!.isEmpty)
                          ? const Icon(
                              Icons.person,
                              size: 70,
                              color: brandColor,
                            )
                          : null,
                    ),
                  ),
                  if (_isUploading)
                    const CircularProgressIndicator(color: brandColor),
                  if (_employee.hasSafetyCourse)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.verified_user,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: brandColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _employee.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: brandColor,
                  ),
                ),
                if (_employee.isDriver)
                  const Padding(
                    padding: EdgeInsets.only(right: 8.0),
                    child: Icon(Icons.drive_eta, color: brandColor, size: 24),
                  ),
              ],
            ),
            Text(
              _employee.jobTitle,
              style: const TextStyle(fontSize: 18, color: Colors.blueGrey),
            ),
            const SizedBox(height: 10),
            if (_employee.hasSafetyCourse)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green),
                ),
                child: const Text(
                  'حاصل على دورة سلامة (Safety)',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(height: 30),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(Icons.star, color: Colors.orange),
                  SizedBox(width: 10),
                  Text(
                    'المهارات والتقييمات',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: brandColor,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(indent: 20, endIndent: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _employee.skillRatings.isEmpty
                  ? const Text('لا توجد تقييمات مسجلة')
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _employee.skillRatings.length,
                      itemBuilder: (context, index) {
                        final ratingMap = _employee.skillRatings[index];
                        final skill =
                            ratingMap['skill_name'] ?? 'مهارة غير معروفة';
                        final rating = ratingMap['rating'] ?? 0;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    skill,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '$rating/10',
                                    style: const TextStyle(
                                      color: brandColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              LinearProgressIndicator(
                                value: rating / 10,
                                backgroundColor: brandColor.withValues(
                                  alpha: 0.1,
                                ),
                                color: brandColor,
                                minHeight: 8,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
