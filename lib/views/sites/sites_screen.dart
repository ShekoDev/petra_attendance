import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/site_model.dart';
import '../../core/theme/app_theme.dart';
import 'add_site_screen.dart';

class SitesScreen extends StatefulWidget {
  const SitesScreen({super.key});

  @override
  State<SitesScreen> createState() => _SitesScreenState();
}

class _SitesScreenState extends State<SitesScreen> {
  final DatabaseService _dbService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Petra - مواقع العمل'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt, color: AppTheme.petraGold, size: 28),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddSiteScreen())).then((_) => setState(() {})),
          ),
        ],
      ),
      body: FutureBuilder<List<ProjectSite>>(
        future: _dbService.fetchSites(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.petraGold));
          }
          final sites = snapshot.data ?? [];
          if (sites.isEmpty) return const Center(child: Text('لا توجد مواقع مسجلة'));

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: sites.length,
            itemBuilder: (context, index) {
              final site = sites[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: AppTheme.petraGold),
                          const SizedBox(width: 8),
                          Expanded(child: Text(site.siteName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                          const Icon(Icons.circle, color: Colors.green, size: 12),
                          const SizedBox(width: 4),
                          const Text('نشط', style: TextStyle(color: Colors.green, fontSize: 12)),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStat(Icons.people, 'عمال', site.workersCount ?? 0),
                          _buildStat(Icons.handyman, 'ماكينات', site.machinesCount ?? 0),
                          _buildStat(Icons.drive_eta, 'سيارات', site.carsCount ?? 0),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStat(IconData icon, String label, int count) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.darkGreen.withOpacity(0.5), size: 20),
        const SizedBox(height: 4),
        Text('$count', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.darkGreen)),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}
