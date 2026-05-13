import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../models/site_model.dart';
import '../../services/database_service.dart';

class AddSiteScreen extends StatefulWidget {
  const AddSiteScreen({super.key});

  @override
  State<AddSiteScreen> createState() => _AddSiteScreenState();
}

class _AddSiteScreenState extends State<AddSiteScreen> {
  final DatabaseService _dbService = DatabaseService();
  final _nameController = TextEditingController();
  final _locationNameController =
      TextEditingController(); // لإدخال العنوان نصياً
  final _workersCountController = TextEditingController();
  final _coreMachinesController = TextEditingController();
  final _carsCountController = TextEditingController();
  final _searchController = TextEditingController();

  LatLng _currentMapCenter = const LatLng(25.2048, 55.2708);
  LatLng? _selectedLocation;
  bool _isLoadingLocation = true;
  bool _isSaving = false;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _askForLocationPermission();
  }

  Future<void> _askForLocationPermission() async {
    if (!kIsWeb && Platform.isWindows) {
      setState(() => _isLoadingLocation = false);
      return;
    }

    var status = await Permission.location.request();

    if (status.isGranted) {
      _determinePosition();
    } else if (status.isPermanentlyDenied) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'صلاحية الموقع مرفوضة دائماً. يرجى تفعيلها من الإعدادات',
            ),
          ),
        );
      }
      openAppSettings();
      setState(() => _isLoadingLocation = false);
    } else {
      setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _determinePosition() async {
    if (!kIsWeb && Platform.isWindows) return;

    setState(() => _isLoadingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('خدمات الموقع غير مفعلة. يرجى تفعيل الـ GPS'),
            ),
          );
        }
        setState(() => _isLoadingLocation = false);
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (mounted) {
        setState(() {
          _currentMapCenter = LatLng(position.latitude, position.longitude);
          _selectedLocation = _currentMapCenter;
          _isLoadingLocation = false;
        });

        if (!kIsWeb && !Platform.isWindows) {
          _mapController.move(_currentMapCenter, 15.0);
        }
      }
    } catch (e) {
      debugPrint("Error getting location: $e");
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
    }
  }

  Future<void> _searchLocation() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() => _isLoadingLocation = true);

    try {
      if (query.contains(',')) {
        final parts = query.split(',');
        if (parts.length == 2) {
          final lat = double.tryParse(parts[0].trim());
          final lng = double.tryParse(parts[1].trim());
          if (lat != null && lng != null) {
            final newLatLng = LatLng(lat, lng);
            setState(() {
              _selectedLocation = newLatLng;
              _currentMapCenter = newLatLng;
              _isLoadingLocation = false;
            });
            _mapController.move(newLatLng, 15.0);
            return;
          }
        }
      }

      String searchTitle = query;
      if (!query.toLowerCase().contains('uae') &&
          !query.toLowerCase().contains('egypt') &&
          !query.contains('مصر') &&
          !query.contains('الامارات')) {
        searchTitle = "$query, Egypt UAE";
      }

      List<Location> locations = await locationFromAddress(searchTitle);

      if (locations.isEmpty) {
        locations = await locationFromAddress(query);
      }

      if (locations.isNotEmpty) {
        final loc = locations.first;
        final newLatLng = LatLng(loc.latitude, loc.longitude);

        setState(() {
          _selectedLocation = newLatLng;
          _currentMapCenter = newLatLng;
          _isLoadingLocation = false;
        });

        _mapController.move(newLatLng, 15.0);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تم العثور على الموقع: $query')),
          );
        }
      } else {
        throw Exception('Location not found');
      }
    } catch (e) {
      setState(() => _isLoadingLocation = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'لم يتم العثور على الموقع. جرب كتابة اسم المنطقة بشكل أدق أو استخدم الإحداثيات',
            ),
          ),
        );
      }
    }
  }

  Future<void> _saveSite() async {
    final name = _nameController.text.trim();
    final location = _locationNameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('برجاء إدخال اسم الموقع')));
      return;
    }

    setState(() => _isSaving = true);

    try {
      final lat = _selectedLocation?.latitude;
      final lng = _selectedLocation?.longitude;

      final site = ProjectSite(
        siteName: name,
        latitude: lat,
        longitude: lng,
        workersCount: int.tryParse(_workersCountController.text),
        machinesCount: int.tryParse(_coreMachinesController.text),
        carsCount: int.tryParse(_carsCountController.text),
      );

      await _dbService.addSite(site);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ موقع العمل بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint('Error saving site: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء الحفظ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const brandColor = Color(0xFF1A3958);
    bool isWindows = !kIsWeb && Platform.isWindows;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة موقع عمل'),
        backgroundColor: brandColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _determinePosition,
            tooltip: 'تحديد موقعي الحالي',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: isWindows
                ? Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.map_outlined,
                            size: 60,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'الخريطة متاحة فقط على الموبايل\nMaps only work on Mobile',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _currentMapCenter,
                          initialZoom: 15.0,
                          onTap: (tapPosition, point) {
                            setState(() {
                              _selectedLocation = point;
                            });
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.petra.attendance',
                          ),
                          if (_selectedLocation != null)
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: _selectedLocation!,
                                  width: 40,
                                  height: 40,
                                  child: const Icon(
                                    Icons.location_on,
                                    color: Colors.red,
                                    size: 40,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      Positioned(
                        top: 10,
                        left: 10,
                        right: 10,
                        child: Card(
                          elevation: 4,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    decoration: const InputDecoration(
                                      hintText:
                                          'ابحث عن مكان أو إحداثيات (25.0, 55.0)',
                                      border: InputBorder.none,
                                    ),
                                    onSubmitted: (_) => _searchLocation(),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.search),
                                  onPressed: _searchLocation,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (_isLoadingLocation)
                        Container(
                          color: Colors.black26,
                          child: const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(color: Colors.white),
                                SizedBox(height: 10),
                                Text(
                                  'جاري جلب الموقع...',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'اسم الموقع',
                        border: OutlineInputBorder(),
                      ),
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _locationNameController,
                      decoration: const InputDecoration(
                        labelText: 'العنوان / المنطقة',
                        border: OutlineInputBorder(),
                      ),
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildNumField(
                            _workersCountController,
                            'عمال',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildNumField(
                            _coreMachinesController,
                            'ماكينات',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildNumField(_carsCountController, 'سيارات'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveSite,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brandColor,
                          foregroundColor: Colors.white,
                        ),
                        child: _isSaving
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'حفظ موقع العمل',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
    );
  }
}
