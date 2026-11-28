import 'dart:convert';
import 'dart:io';

class SavedJourneyProgress {
  final int levelIndex;
  final int noor;
  final int sin;
  final String stage;
  final int bestNoor;

  const SavedJourneyProgress({
    required this.levelIndex,
    required this.noor,
    required this.sin,
    required this.stage,
    required this.bestNoor,
  });

  Map<String, dynamic> toJson() {
    return {
      'level_index': levelIndex,
      'noor': noor,
      'sin': sin,
      'stage': stage,
      'best_noor': bestNoor,
    };
  }

  factory SavedJourneyProgress.fromJson(Map<String, dynamic> json) {
    return SavedJourneyProgress(
      levelIndex: (json['level_index'] as num?)?.toInt() ?? 0,
      noor: (json['noor'] as num?)?.toInt() ?? 20,
      sin: (json['sin'] as num?)?.toInt() ?? 0,
      stage: (json['stage'] ?? 'Childhood').toString(),
      bestNoor: (json['best_noor'] as num?)?.toInt() ?? 0,
    );
  }
}

class SaveStorageService {
  static const String defaultFileName = 'sirat_progress.json';

  Future<File> _resolveFile({
    Directory? baseDirectory,
    String fileName = defaultFileName,
  }) async {
    final Directory targetDir = baseDirectory ?? Directory.systemTemp;
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }
    return File('${targetDir.path}${Platform.pathSeparator}$fileName');
  }

  Future<void> saveProgress(
    SavedJourneyProgress progress, {
    Directory? baseDirectory,
    String fileName = defaultFileName,
  }) async {
    final file = await _resolveFile(
      baseDirectory: baseDirectory,
      fileName: fileName,
    );
    final payload = jsonEncode(progress.toJson());
    await file.writeAsString(payload, flush: true);
  }

  Future<SavedJourneyProgress?> loadProgress({
    Directory? baseDirectory,
    String fileName = defaultFileName,
  }) async {
    final file = await _resolveFile(
      baseDirectory: baseDirectory,
      fileName: fileName,
    );
    if (!await file.exists()) {
      return null;
    }

    final raw = await file.readAsString();
    if (raw.trim().isEmpty) {
      return null;
    }

    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }

    return SavedJourneyProgress.fromJson(decoded);
  }

  Future<void> clearProgress({
    Directory? baseDirectory,
    String fileName = defaultFileName,
  }) async {
    final file = await _resolveFile(
      baseDirectory: baseDirectory,
      fileName: fileName,
    );
    if (await file.exists()) {
      await file.delete();
    }
  }
}
