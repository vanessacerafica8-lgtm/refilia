import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/water_station.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // Fetch all water stations
  Future<List<WaterStation>> getWaterStations() async {
    try {
      final response = await _client
          .from('water_stations')
          .select()
          .order('created_at', ascending: false);
      
      return (response as List).map((json) => WaterStation.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch water stations: $e');
    }
  }

  // Create a new water station
  Future<WaterStation> createWaterStation(WaterStation station) async {
    try {
      final response = await _client
          .from('water_stations')
          .insert(station.toJson())
          .select()
          .single();
      
      return WaterStation.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create water station: $e');
    }
  }

  // Update a water station
  Future<WaterStation> updateWaterStation(String id, WaterStation station) async {
    try {
      final response = await _client
          .from('water_stations')
          .update(station.toJson())
          .eq('id', id)
          .select()
          .single();
      
      return WaterStation.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update water station: $e');
    }
  }

  // Delete a water station
  Future<void> deleteWaterStation(String id) async {
    try {
      await _client
          .from('water_stations')
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete water station: $e');
    }
  }

  // Update available gallons
  Future<WaterStation> updateAvailableGallons(String id, int newGallons) async {
    try {
      final response = await _client
          .from('water_stations')
          .update({
            'available_gallons': newGallons,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .select()
          .single();
      
      return WaterStation.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update available gallons: $e');
    }
  }

  // Upload image to Supabase Storage
  Future<String?> uploadImage(Uint8List imageBytes, String fileName) async {
    try {
      final String path = 'stations/$fileName';

      await _client.storage
          .from('water-station-images')
          .uploadBinary(path, imageBytes, fileOptions: const FileOptions(upsert: true));

      final String publicUrl = _client.storage
          .from('water-station-images')
          .getPublicUrl(path);

      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  // Delete image from Supabase Storage
  Future<void> deleteImage(String imageUrl) async {
    try {
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      final bucketIndex = pathSegments.indexOf('water-station-images');
      if (bucketIndex != -1 && bucketIndex < pathSegments.length - 1) {
        final filePath = pathSegments.sublist(bucketIndex + 1).join('/');
        await _client.storage.from('water-station-images').remove([filePath]);
      }
    } catch (e) {
      // Silently fail if image deletion fails
    }
  }
}
