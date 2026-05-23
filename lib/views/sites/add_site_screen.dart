import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as geo;
import '../../core/theme/app_theme.dart';
import '../../core/services/supabase_service.dart';
import '../../core/constants/app_constants.dart';
import '../../models/site_model.dart';
import '../../services/database_service.dart';

class AddSiteScreen extends StatefulWidget {
  const AddSiteScreen({super.key});

  @override
  State<AddSiteScreen> createState() => _AddSiteScreenState();
}

class _AddSiteScreenState extends State<AddSiteScreen> {
  final _supabaseService = SupabaseService();
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _searchController = TextEditingController();
  
  int _requiredMasters = 0;
  int _requiredHelpers = 0;
  int _machinesCount = 0;
  int _carsCount = 0;
  
  LatLng _selectedLocation = const LatLng(25.2048, 55.2708);
  GoogleMapController? _mapController;
  
  XFile? _pickedImage;
  bool _isLoading = false;
  bool _isLocating = false;
  
  List<Map<String, dynamic>> _availableServices = [];
  String? _selectedService;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    try {
      final db = DatabaseService();
      final services = await db.fetchServiceSkills();
      setState(() {
        _availableServices = services.map((s) => {'name': s.name}).toList();
      });
    } catch (e) {
      debugPrint("Error services: $e");
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition();
        LatLng currentLatLng = LatLng(position.latitude, position.longitude);
        setState(() => _selectedLocation = currentLatLng);
        _mapController?.animateCamera(CameraUpdate.newLatLngZoom(currentLatLng, 15));
      }
    } catch (e) {
      debugPrint("Error location: $e");
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _searchPlace() async {
    if (_searchController.text.isEmpty) return;
    try {
      List<geo.Location> locations = await geo.locationFromAddress(_searchController.text);
      if (locations.isNotEmpty) {
        LatLng searchLatLng = LatLng(locations.first.latitude, locations.first.longitude);
        setState(() => _selectedLocation = searchLatLng);
        _mapController?.animateCamera(CameraUpdate.newLatLngZoom(searchLatLng, 15));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لم يتم العثور على الموقع')));
      }
    }
  }

  Future<void> _saveSite() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedService == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('من فضلك اختر نوع الخدمة')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? imageUrl;
      if (_pickedImage != null) {
        final bytes = await _pickedImage!.readAsBytes();
        final fileName = 'site_${DateTime.now().millisecondsSinceEpoch}.jpg';
        imageUrl = await _supabaseService.uploadFile(AppConstants.bucketSiteImages, fileName, bytes);
      }

      final site = ProjectSite(
        siteName: _nameController.text.trim(),
        location: _locationController.text.trim(),
        latitude: _selectedLocation.latitude,
        longitude: _selectedLocation.longitude,
        serviceType: _selectedService,
        requiredMasters: _requiredMasters,
        requiredHelpers: _requiredHelpers,
        workersCount: _requiredMasters + _requiredHelpers,
        machinesCount: _machinesCount,
        carsCount: _carsCount,
        imageUrl: imageUrl,
      );

      await _supabaseService.upsert(AppConstants.tableSites, site.toJson());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الموقع بنجاح')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إضافة موقع عمل جديد', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('البيانات الأساسية للموقع', Icons.business_rounded),
                    _buildTextField(_nameController, 'اسم الموقع / المشروع', Icons.apartment_rounded, validator: (v) => v!.isEmpty ? 'مطلوب' : null),
                    const SizedBox(height: 15),
                    _buildTextField(_locationController, 'العنوان أو المنطقة', Icons.location_on_rounded),
                    const SizedBox(height: 25),
                    
                    _buildSectionTitle('نوع الخدمة المعتمدة', Icons.category_rounded),
                    _buildServiceDropdown(),
                    const SizedBox(height: 25),

                    _buildSectionTitle('تحديد الموقع على الخريطة', Icons.map_rounded),
                    _buildMapContainer(),
                    const SizedBox(height: 25),

                    _buildSectionTitle('المتطلبات التشغيلية', Icons.engineering_rounded),
                    _buildOperationalCounters(),
                    const SizedBox(height: 25),

                    _buildSectionTitle('توثيق الموقع', Icons.camera_alt_rounded),
                    _buildImagePicker(),
                    const SizedBox(height: 40),

                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryDark),
                        onPressed: _saveSite,
                        child: Text('اعتماد وحفظ الموقع', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.gold, size: 24),
          const SizedBox(width: 12),
          Text(title, style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      validator: validator,
      style: GoogleFonts.cairo(color: AppTheme.primaryDark),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.cairo(color: AppTheme.textGrey),
        prefixIcon: Icon(icon, color: AppTheme.primaryDark),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildServiceDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedService,
      isExpanded: true,
      style: GoogleFonts.cairo(color: AppTheme.primaryDark),
      decoration: InputDecoration(
        labelText: 'اختر الخدمة من القائمة',
        labelStyle: GoogleFonts.cairo(),
        prefixIcon: Icon(Icons.list_alt_rounded, color: AppTheme.primaryDark),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: _availableServices.map((s) => DropdownMenuItem(
        value: s['name'] as String,
        child: Text(s['name'], style: GoogleFonts.cairo()),
      )).toList(),
      onChanged: (val) => setState(() => _selectedService = val),
    );
  }

  Widget _buildMapContainer() {
    return Column(
      children: [
        Container(
          height: 250,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15), 
            border: Border.all(color: AppTheme.primaryDark.withOpacity(0.3))
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: GoogleMap(
              initialCameraPosition: CameraPosition(target: _selectedLocation, zoom: 14),
              onMapCreated: (controller) => _mapController = controller,
              onTap: (LatLng location) => setState(() => _selectedLocation = location),
              zoomControlsEnabled: false,
              markers: {
                Marker(markerId: const MarkerId('selected'), position: _selectedLocation),
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                style: GoogleFonts.cairo(),
                decoration: InputDecoration(
                  hintText: 'ابحث عن مكان...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _searchPlace),
                ),
                onSubmitted: (_) => _searchPlace(),
              ),
            ),
            const SizedBox(width: 10),
            FloatingActionButton(
              heroTag: 'loc',
              mini: true,
              onPressed: _getCurrentLocation,
              backgroundColor: AppTheme.primaryDark,
              child: _isLocating 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) 
                : const Icon(Icons.my_location, color: AppTheme.gold),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOperationalCounters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryDark.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppTheme.primaryDark.withOpacity(0.1))
      ),
      child: Column(
        children: [
          _buildCounterRow('عدد المعلمين المطلوبين', _requiredMasters, (v) => setState(() => _requiredMasters = v)),
          const Divider(),
          _buildCounterRow('عدد المساعدين المطلوبين', _requiredHelpers, (v) => setState(() => _requiredHelpers = v)),
          const Divider(),
          _buildCounterRow('عدد الماكينات', _machinesCount, (v) => setState(() => _machinesCount = v)),
          const Divider(),
          _buildCounterRow('عدد السيارات', _carsCount, (v) => setState(() => _carsCount = v)),
        ],
      ),
    );
  }

  Widget _buildCounterRow(String label, int value, Function(int) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.cairo(fontWeight: FontWeight.w500)),
          Row(
            children: [
              _buildCounterBtn(Icons.remove, () => value > 0 ? onChanged(value - 1) : null),
              Container(
                width: 40,
                alignment: Alignment.center,
                child: Text('$value', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
              ),
              _buildCounterBtn(Icons.add, () => onChanged(value + 1)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildCounterBtn(IconData icon, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: AppTheme.primaryDark, borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: () async {
        final picker = ImagePicker();
        final img = await picker.pickImage(source: ImageSource.camera, imageQuality: 70);
        if (img != null) setState(() => _pickedImage = img);
      },
      child: Container(
        width: double.infinity,
        height: 150,
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(15), 
          border: Border.all(color: AppTheme.primaryDark.withOpacity(0.2))
        ),
        child: _pickedImage == null
            ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.add_a_photo_rounded, color: AppTheme.gold, size: 40),
                const SizedBox(height: 10),
                Text('التقط صورة لتوثيق الموقع', style: GoogleFonts.cairo(color: AppTheme.primaryDark)),
              ])
            : ClipRRect(
                borderRadius: BorderRadius.circular(15), 
                child: kIsWeb ? Image.network(_pickedImage!.path, fit: BoxFit.cover) : Image.file(File(_pickedImage!.path), fit: BoxFit.cover)
              ),
      ),
    );
  }
}
