import 'package:flutter/material.dart';
import '../models/site_model.dart';
import '../core/services/supabase_service.dart';
import '../core/constants/app_constants.dart';

class SiteProvider with ChangeNotifier {
  final SupabaseService _db = SupabaseService();
  List<ProjectSite> _sites = [];
  bool _isLoading = false;

  List<ProjectSite> get sites => _sites;
  bool get isLoading => _isLoading;

  Future<void> loadSites() async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _db.fetchAll(AppConstants.tableSites, orderColumn: 'site_name', ascending: true);
      _sites = data.map((e) => ProjectSite.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error loading sites: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addSite(ProjectSite site) async {
    await _db.upsert(AppConstants.tableSites, site.toJson());
    await loadSites();
  }

  Future<void> updateSite(ProjectSite site) async {
    if (site.id == null) return;
    await _db.update(AppConstants.tableSites, site.toJson(), site.id);
    await loadSites();
  }

  Future<void> deleteSite(int id) async {
    await _db.delete(AppConstants.tableSites, id);
    await loadSites();
  }
}
