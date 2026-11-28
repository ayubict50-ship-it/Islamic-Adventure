import 'dart:convert';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import '../models/journey_node.dart';

class JourneyRepository {
  final AssetBundle _bundle;
  final String _assetPath;

  const JourneyRepository({
    AssetBundle? bundle,
    String assetPath = 'assets/data/journey_levels.json',
  })  : _bundle = bundle ?? rootBundle,
        _assetPath = assetPath;

  Future<JourneyData> loadJourneyData() async {
    final rawJson = await _bundle.loadString(_assetPath);
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) {
      throw const FormatException('journey_levels.json must contain a JSON object.');
    }
    return JourneyData.fromJson(Map<String, dynamic>.from(decoded));
  }
}
