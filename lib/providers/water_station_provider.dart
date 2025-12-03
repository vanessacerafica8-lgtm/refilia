import 'package:flutter/material.dart';
import '../models/water_station.dart';
import '../services/supabase_service.dart';

class WaterStationProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  
  List<WaterStation> _stations = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';

  List<WaterStation> get stations => _stations;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;

  // Get filtered stations based on search
  List<WaterStation> get filteredStations {
    if (_searchQuery.isEmpty) return _stations;
    
    final query = _searchQuery.toLowerCase();
    return _stations.where((station) {
      return station.stationName.toLowerCase().contains(query) ||
             station.location.toLowerCase().contains(query) ||
             (station.description?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  // Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Get stations by type
  List<WaterStation> getStationsByType(String type) {
    if (type == 'All') return _stations;
    return _stations.where((station) => station.stationType == type).toList();
  }

  // Get low stock stations
  List<WaterStation> get lowStockStations => 
      _stations.where((station) => station.isLowStock).toList();

  // Get total stations count
  int get totalStationsCount => _stations.length;

  // Get total available gallons
  int get totalAvailableGallons => 
      _stations.fold(0, (sum, station) => sum + station.availableGallons);

  // Fetch all water stations
  Future<void> fetchWaterStations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _stations = await _supabaseService.getWaterStations();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a new water station
  Future<void> addWaterStation(WaterStation station) async {
    try {
      final newStation = await _supabaseService.createWaterStation(station);
      _stations.insert(0, newStation);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Update a water station
  Future<void> updateWaterStation(String id, WaterStation station) async {
    try {
      final updatedStation = await _supabaseService.updateWaterStation(id, station);
      final index = _stations.indexWhere((s) => s.id == id);
      if (index != -1) {
        _stations[index] = updatedStation;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Delete a water station
  Future<void> deleteWaterStation(String id) async {
    try {
      await _supabaseService.deleteWaterStation(id);
      _stations.removeWhere((station) => station.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Update available gallons
  Future<void> updateAvailableGallons(String id, int newGallons) async {
    try {
      final updatedStation = await _supabaseService.updateAvailableGallons(id, newGallons);
      final index = _stations.indexWhere((s) => s.id == id);
      if (index != -1) {
        _stations[index] = updatedStation;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
