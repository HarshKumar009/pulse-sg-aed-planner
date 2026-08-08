import 'dart:convert';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../models/aed_model.dart';

abstract class AEDLocalDataSource {
  Future<List<AEDModel>> getAEDsFromGeoJson();
}

class AEDLocalDataSourceImpl implements AEDLocalDataSource {
  @override
  Future<List<AEDModel>> getAEDsFromGeoJson() async {
    try {
      // 1. Read GeoJSON file from Flutter assets
      final String jsonString = await rootBundle.loadString(AppConstants.geoJsonAssetPath);

      // 2. Decode JSON String
      final Map<String, dynamic> jsonMap = json.decode(jsonString);

      // 3. Extract Features List
      final List<dynamic> features = jsonMap['features'] ?? [];

      // 4. Map each feature object to AEDModel
      return features.map((feature) => AEDModel.fromJson(feature)).toList();
    } catch (e) {
      throw Exception('Failed to load AED GeoJSON data: $e');
    }
  }
}