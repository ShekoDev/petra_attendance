import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/site_provider.dart';
import '../../models/site_model.dart';
import '../../services/database_service.dart';
import 'add_site_screen.dart';

class SitesScreen extends StatefulWidget {
  const SitesScreen({super.key});

  @override
  State<SitesScreen> createState() => _SitesScreenState();
}

class _SitesScreenState extends State<SitesScreen> {
  GoogleMapController? _googleMapController;
  ProjectSite? _selectedSite;
  List<Map<String, dynamic>> _services = [];
  bool _isLoadingServices = true;
  String _mapSearchQuery = "";
  final TextEditingController _mapSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SiteProvider>().loadSites();
      _fetchServices();
    });
  }

  Future<void> _fetchServices() async {
    try {
      final db = DatabaseService();
      final data = await db.fetchServiceSkills();
      setState(() {
        _services = data.map((s) => {'name': s.name, 'category': s.category}).toList();
        _isLoadingServices = false;
      });
    } catch (e) {
      debugPrint("Error services: $e");
      setState(() => _isLoadingServices = false);
    }
  }

  void _moveToSite(ProjectSite site) {
    setState(() => _selectedSite = site);
    if (site.latitude != null && site.longitude != null) {
      _googleMapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(site.latitude!, site.longitude!),
            zoom: 15,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final siteProvider = context.watch<SiteProvider>();

    return DefaultTabController(
      length: _services.isEmpty ? 1 : _services.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text('إدارة مواقع العمل', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          bottom: _isLoadingServices 
            ? const PreferredSize(preferredSize: Size.fromHeight(4), child: LinearProgressIndicator())
            : TabBar(
                isScrollable: true,
                labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                tabs: _services.map((s) => Tab(text: s['name'])).toList(),
              ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add_location_alt_rounded, color: AppTheme.gold),
              onPressed: () async {
                final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddSiteScreen()));
                if (result == true && mounted) context.read<SiteProvider>().loadSites();
              },
            )
          ],
        ),
        body: _isLoadingServices 
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              children: _services.map((service) {
                final filteredSites = siteProvider.sites.where((s) => s.serviceType == service['name']).toList();
                return Column(
                  children: [
                    Expanded(flex: 3, child: _buildMapSection(filteredSites, theme)),
                    Expanded(flex: 4, child: _buildListSection(filteredSites, theme)),
                  ],
                );
              }).toList(),
            ),
      ),
    );
  }

  Widget _buildMapSection(List<ProjectSite> sites, ThemeData theme) {
    final filteredSites = sites.where((s) => s.siteName.toLowerCase().contains(_mapSearchQuery.toLowerCase())).toList();
    
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: const CameraPosition(target: LatLng(25.2048, 55.2708), zoom: 11),
          onMapCreated: (controller) => _googleMapController = controller,
          markers: filteredSites.map((s) => Marker(
            markerId: MarkerId(s.id.toString()),
            position: LatLng(s.latitude ?? 0, s.longitude ?? 0),
            infoWindow: InfoWindow(title: s.siteName),
            onTap: () => setState(() => _selectedSite = s),
          )).toSet(),
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
        ),
        Positioned(
          top: 15,
          left: 15,
          right: 15,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withOpacity(0.9),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
            ),
            child: TextField(
              controller: _mapSearchController,
              style: GoogleFonts.cairo(),
              decoration: InputDecoration(
                hintText: 'بحث في المواقع...',
                hintStyle: GoogleFonts.cairo(),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                icon: Icon(Icons.search, color: AppTheme.primaryDark),
                suffixIcon: _mapSearchQuery.isNotEmpty 
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _mapSearchController.clear();
                        setState(() => _mapSearchQuery = "");
                      },
                    ) 
                  : null,
              ),
              onChanged: (value) => setState(() => _mapSearchQuery = value),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildListSection(List<ProjectSite> sites, ThemeData theme) {
    final filteredSites = sites.where((s) => s.siteName.toLowerCase().contains(_mapSearchQuery.toLowerCase())).toList();
    
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface, 
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Text('المواقع النشطة (${filteredSites.length})', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
          ),
          Expanded(
            child: filteredSites.isEmpty
                ? const Center(child: Text('لا توجد نتائج للبحث'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredSites.length,
                    itemBuilder: (context, index) {
                      final site = filteredSites[index];
                      return _buildSiteListItem(site, theme);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSiteListItem(ProjectSite site, ThemeData theme) {
    final isSelected = _selectedSite?.id == site.id;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: isSelected ? 6 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: isSelected ? AppTheme.gold : Colors.transparent, width: 2)
      ),
      child: ExpansionTile(
        key: PageStorageKey(site.id),
        initiallyExpanded: isSelected,
        onExpansionChanged: (val) {
          if (val) _moveToSite(site);
        },
        leading: Container(
          width: 50, height: 50,
          decoration: BoxDecoration(
            color: AppTheme.primaryDark.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            image: site.imageUrl != null ? DecorationImage(image: NetworkImage(site.imageUrl!), fit: BoxFit.cover) : null
          ),
          child: site.imageUrl == null ? const Icon(Icons.apartment_rounded, color: AppTheme.primaryDark) : null,
        ),
        title: Text(site.siteName, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Text(site.location ?? 'بدون عنوان', style: GoogleFonts.cairo(fontSize: 12, color: AppTheme.textGrey), maxLines: 1),
        trailing: IconButton(
          icon: const Icon(Icons.delete_sweep_rounded, color: AppTheme.errorRed),
          onPressed: () => _confirmDeleteSite(site),
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryDark.withOpacity(0.02),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(15))
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildInfoBadge(Icons.star, '${site.requiredMasters ?? 0}', 'معلم', AppTheme.gold),
                    _buildInfoBadge(Icons.person, '${site.requiredHelpers ?? 0}', 'مساعد', Colors.blue),
                    _buildInfoBadge(Icons.settings, '${site.machinesCount ?? 0}', 'ماكينة', Colors.orange),
                    _buildInfoBadge(Icons.drive_eta, '${site.carsCount ?? 0}', 'سيارة', AppTheme.primaryDark),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.edit_note_rounded, size: 18),
                        label: Text('تعديل البيانات', style: GoogleFonts.cairo(fontSize: 13)),
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryDark, foregroundColor: Colors.white, padding: const EdgeInsets.all(12)),
                        onPressed: () => _showEditSiteDialog(site),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.my_location, size: 18),
                        label: Text('تحديد المكان', style: GoogleFonts.cairo(fontSize: 13)),
                        style: OutlinedButton.styleFrom(foregroundColor: AppTheme.gold, side: const BorderSide(color: AppTheme.gold), padding: const EdgeInsets.all(12)),
                        onPressed: () => _moveToSite(site),
                      ),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String value, String label, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: GoogleFonts.cairo(fontSize: 10, color: AppTheme.textGrey)),
      ],
    );
  }

  void _confirmDeleteSite(ProjectSite site) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('حذف الموقع', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: Text('هل أنت متأكد من حذف موقع "${site.siteName}"؟', style: GoogleFonts.cairo()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('إلغاء', style: GoogleFonts.cairo(color: AppTheme.textGrey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            onPressed: () async {
              if (site.id != null) {
                await context.read<SiteProvider>().deleteSite(site.id!);
                if (mounted) Navigator.pop(context);
              }
            },
            child: Text('تأكيد الحذف', style: GoogleFonts.cairo(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEditSiteDialog(ProjectSite site) async {
    final nameController = TextEditingController(text: site.siteName);
    final locationController = TextEditingController(text: site.location ?? '');
    final mastersController = TextEditingController(text: site.requiredMasters?.toString() ?? '1');
    final helpersController = TextEditingController(text: site.requiredHelpers?.toString() ?? '3');
    final machinesController = TextEditingController(text: site.machinesCount?.toString() ?? '1');
    final carsController = TextEditingController(text: site.carsCount?.toString() ?? '1');
    LatLng selectedPos = LatLng(site.latitude ?? 25.2048, site.longitude ?? 55.2708);

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
          height: MediaQuery.of(context).size.height * 0.9,
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 25),
          decoration: const BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Text('تحديث بيانات الموقع', style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                const SizedBox(height: 25),
                _buildModalField(nameController, 'اسم الموقع', Icons.apartment),
                const SizedBox(height: 15),
                _buildModalField(locationController, 'العنوان', Icons.location_on),
                const SizedBox(height: 25),
                Container(
                  height: 180, decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: AppTheme.primaryDark.withOpacity(0.2))),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14), 
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(target: selectedPos, zoom: 14), 
                      onTap: (latLng) => setModalState(() => selectedPos = latLng), 
                      markers: {Marker(markerId: const MarkerId('edit'), position: selectedPos)},
                      zoomControlsEnabled: false,
                      mapToolbarEnabled: false,
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                Row(children: [Expanded(child: _buildModalField(mastersController, 'المعلمين', Icons.star, isNum: true)), const SizedBox(width: 10), Expanded(child: _buildModalField(helpersController, 'المساعدين', Icons.person, isNum: true))]),
                const SizedBox(height: 15),
                Row(children: [Expanded(child: _buildModalField(machinesController, 'الماكينات', Icons.settings, isNum: true)), const SizedBox(width: 10), Expanded(child: _buildModalField(carsController, 'السيارات', Icons.drive_eta, isNum: true))]),
                const SizedBox(height: 35),
                SizedBox(width: double.infinity, height: 55, child: ElevatedButton(onPressed: () async {
                  final updated = ProjectSite(id: site.id, siteName: nameController.text, location: locationController.text, serviceType: site.serviceType, latitude: selectedPos.latitude, longitude: selectedPos.longitude, requiredMasters: int.tryParse(mastersController.text) ?? 0, requiredHelpers: int.tryParse(helpersController.text) ?? 0, machinesCount: int.tryParse(machinesController.text) ?? 0, carsCount: int.tryParse(carsController.text) ?? 0, imageUrl: site.imageUrl);
                  await context.read<SiteProvider>().updateSite(updated);
                  if (context.mounted) Navigator.pop(context);
                }, child: Text('حفظ التعديلات المعتمدة', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)))),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
        },
      ),
    );
  }

  Widget _buildModalField(TextEditingController controller, String label, IconData icon, {bool isNum = false}) {
    return TextField(
      controller: controller, 
      keyboardType: isNum ? TextInputType.number : TextInputType.text,
      style: GoogleFonts.cairo(),
      decoration: InputDecoration(
        labelText: label, 
        labelStyle: GoogleFonts.cairo(),
        prefixIcon: Icon(icon, size: 20, color: AppTheme.primaryDark),
      ),
    );
  }
}
