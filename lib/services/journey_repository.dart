import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/journey_node.dart';

class JourneyRepository {
  static const String defaultAssetPath = 'assets/data/journey_levels.json';

  final AssetBundle _bundle;

  const JourneyRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  Future<JourneyData> loadJourneyData({
    String assetPath = defaultAssetPath,
  }) async {
    final rawJson = await _bundle.loadString(assetPath);
    final decoded = jsonDecode(rawJson);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid journey data root format.');
    }

    return JourneyData.fromJson(decoded);
  }
}
