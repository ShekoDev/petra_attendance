import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/employee_model.dart';
import '../../models/service_skill_model.dart';
import '../../services/database_service.dart';
import '../../core/theme/app_theme.dart';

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

  Color _getSkillColor(int rating) {
    if (rating >= 8) return Colors.green;
    if (rating >= 5) return Colors.orange;
    return Colors.red;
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
        final bytes = await pickedFile.readAsBytes();
        final fileName = 'profile_${_employee.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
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
          }
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _showManageSkillsDialog() async {
    final allSkills = await _dbService.fetchServiceSkills();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            children: [
              const Text('تخصيص مهارات للموظف', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Amiri')),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: allSkills.length,
                  itemBuilder: (context, index) {
                    final skill = allSkills[index];
                    return ListTile(
                      title: Text(skill.name, style: const TextStyle(fontFamily: 'Amiri')),
                      subtitle: Text(skill.category),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_circle, color: AppTheme.primaryGreen),
                        onPressed: () async {
                          if (_employee.id != null) {
                            await _dbService.assignSkillToEmployee(_employee.id!, skill.id!);
                            if (context.mounted) Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إضافة المهارة')));
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderInfo(),
                  const SizedBox(height: 30),
                  _buildSectionTitle('البيانات الأساسية', Icons.badge_outlined),
                  _buildInfoGrid(),
                  const SizedBox(height: 30),
                  _buildSectionTitle('المصفوفة الفنية (Skill Matrix)', Icons.analytics_outlined),
                  const SizedBox(height: 15),
                  _buildSkillsList(),
                  const SizedBox(height: 20),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: _showManageSkillsDialog,
                      icon: const Icon(Icons.add_moderator),
                      label: const Text('إضافة مهارات معتمدة', style: TextStyle(fontFamily: 'Amiri')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primaryGreen,
                        side: const BorderSide(color: AppTheme.primaryGreen),
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      stretch: true,
      backgroundColor: AppTheme.darkGreen,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (_employee.imageUrl != null)
              Image.network(_employee.imageUrl!, fit: BoxFit.cover)
            else
              Container(
                color: AppTheme.darkGreen,
                child: Icon(Icons.person, size: 100, color: AppTheme.petraGold.withOpacity(0.5)),
              ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_employee.name, style: GoogleFonts.cairo(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  Text(_employee.jobTitle, style: GoogleFonts.cairo(color: AppTheme.petraGold, fontSize: 16)),
                ],
              ),
            ),
            Positioned(
              top: 50,
              left: 20,
              child: FloatingActionButton.small(
                onPressed: _updateProfileImage,
                backgroundColor: AppTheme.petraGold,
                child: const Icon(Icons.camera_alt, color: AppTheme.darkGreen),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderInfo() {
    return Row(
      children: [
        if (_employee.hasSafetyCourse)
          _buildChip(Icons.verified_user, 'Safety Certified', Colors.green),
        const SizedBox(width: 8),
        if (_employee.isDriver)
          _buildChip(Icons.drive_eta, 'Driver', Colors.blue),
      ],
    );
  }

  Widget _buildChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.3))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(label, style: GoogleFonts.cairo(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.darkGreen, size: 22),
        const SizedBox(width: 8),
        Text(title, style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkGreen)),
      ],
    );
  }

  Widget _buildInfoGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.5,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: [
        _buildInfoCard('المستوى المهني', _employee.skillLevel),
        _buildInfoCard('الحالة', _employee.isActive ? 'نشط' : 'غير نشط'),
        _buildInfoCard('القسم', 'العمليات الميدانية'),
        _buildInfoCard('رقم التعريف', 'Petra-${_employee.id ?? "NEW"}'),
      ],
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppTheme.proGrey, borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: GoogleFonts.cairo(fontSize: 10, color: Colors.grey)),
          Text(value, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.darkGreen)),
        ],
      ),
    );
  }

  Widget _buildSkillsList() {
    if (_employee.skillRatings.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppTheme.proGrey, borderRadius: BorderRadius.circular(15)),
        child: Center(child: Text('لا توجد تقييمات مهارات مسجلة', style: GoogleFonts.cairo(color: Colors.grey))),
      );
    }

    return Column(
      children: _employee.skillRatings.map((skill) {
        final rating = (skill['rating'] as num).toInt();
        final color = _getSkillColor(rating);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: color.withOpacity(0.05), blurRadius: 10, spreadRadius: 2)],
            border: Border.all(color: color.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(skill['skill_name'], style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text('$rating/10', style: GoogleFonts.cairo(color: color, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: rating / 10,
                  backgroundColor: color.withOpacity(0.1),
                  color: color,
                  minHeight: 10,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
