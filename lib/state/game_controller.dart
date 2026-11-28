import 'package:flutter/foundation.dart';
import '../models/journey_node.dart';
import '../services/journey_repository.dart';
import '../services/save_storage_service.dart';

class GameController extends ChangeNotifier {
  final JourneyRepository _repository;
  final SaveStorageService _storageService;

  GameController({
    JourneyRepository? repository,
    SaveStorageService? storageService,
  })  : _repository = repository ?? const JourneyRepository(),
        _storageService = storageService ?? SaveStorageService();

  bool _isLoading = false;
  String? _errorMessage;
  JourneyData? _journeyData;

  int _currentLevelIndex = 0;
  int _noor = 20;
  int _sin = 0;
  int _bestNoor = 20;
  String _currentStage = 'Childhood';
  String? _lastOutcomeText;
  bool _showShirkWarning = false;
  bool _canPerformTawbah = false;
  bool _hasPerformedTawbahForCurrentChoice = false;
  bool _hasSavedProgress = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  JourneyData? get journeyData => _journeyData;
  int get currentLevelIndex => _currentLevelIndex;
  int get noor => _noor;
  int get sin => _sin;
  int get bestNoor => _bestNoor;
  String get currentStage => _currentStage;
  String? get lastOutcomeText => _lastOutcomeText;
  bool get showShirkWarning => _showShirkWarning;
  bool get canPerformTawbah =>
      _canPerformTawbah && !_hasPerformedTawbahForCurrentChoice;
  bool get hasPerformedTawbahForCurrentChoice =>
      _hasPerformedTawbahForCurrentChoice;
  bool get hasSavedProgress => _hasSavedProgress;

  List<JourneyLevel> get levels => _journeyData?.levels ?? const [];

  JourneyLevel? get currentLevel {
    if (levels.isEmpty || _currentLevelIndex >= levels.length) {
      return null;
    }
    return levels[_currentLevelIndex];
  }

  bool get isJourneyCompleted =>
      levels.isNotEmpty && _currentLevelIndex >= levels.length;

  Future<void> loadJourney({bool restoreSaved = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _repository.loadJourneyData();
      _journeyData = data;
      _resetStatsToStarting(data);

      final saved = await _storageService.loadProgress();
      _hasSavedProgress = saved != null;

      if (restoreSaved && saved != null) {
        _applySavedProgress(saved);
      }
    } catch (e) {
      _errorMessage = 'গেইমের ডেটা লোড করতে সমস্যা হয়েছে: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _resetStatsToStarting(JourneyData data) {
    _currentLevelIndex = 0;
    _noor = data.startingStats.noor;
    _sin = data.startingStats.sin;
    _bestNoor = _noor > _bestNoor ? _noor : _bestNoor;
    _currentStage = data.startingStats.stage;
    _lastOutcomeText = null;
    _showShirkWarning = false;
    _canPerformTawbah = false;
    _hasPerformedTawbahForCurrentChoice = false;
  }

  void _applySavedProgress(SavedJourneyProgress saved) {
    final maxIndex = levels.isEmpty ? 0 : levels.length;
    _currentLevelIndex = saved.levelIndex.clamp(0, maxIndex);
    _noor = saved.noor.clamp(0, 999);
    _sin = saved.sin.clamp(0, 999);
    _bestNoor = saved.bestNoor > _noor ? saved.bestNoor : _noor;
    if (_currentLevelIndex < levels.length) {
      _currentStage = levels[_currentLevelIndex].stage;
    } else {
      _currentStage = saved.stage;
    }
    _lastOutcomeText = null;
    _showShirkWarning = false;
    _canPerformTawbah = false;
    _hasPerformedTawbahForCurrentChoice = false;
  }

  Future<void> _persistCurrentProgress() async {
    if (_noor > _bestNoor) {
      _bestNoor = _noor;
    }
    final progress = SavedJourneyProgress(
      levelIndex: _currentLevelIndex,
      noor: _noor,
      sin: _sin,
      stage: _currentStage,
      bestNoor: _bestNoor,
    );
    await _storageService.saveProgress(progress);
    _hasSavedProgress = true;
  }

  void selectChoice(JourneyChoice choice) {
    _noor = (_noor + choice.noorDelta).clamp(0, 999);
    _sin = (_sin + choice.sinDelta).clamp(0, 999);
    if (_noor > _bestNoor) {
      _bestNoor = _noor;
    }
    _lastOutcomeText = choice.outcomeText;
    _showShirkWarning = choice.isShirk;
    _canPerformTawbah = choice.allowTawbah || choice.isShirk;
    _hasPerformedTawbahForCurrentChoice = false;
    notifyListeners();
    _persistCurrentProgress();
  }

  void performTawbah() {
    if (!canPerformTawbah) return;

    final sinReduction = (_sin * 0.5).ceil().clamp(5, _sin);
    _sin = (_sin - sinReduction).clamp(0, 999);
    _noor = (_noor + 15).clamp(0, 999);
    if (_noor > _bestNoor) {
      _bestNoor = _noor;
    }
    _showShirkWarning = false;
    _hasPerformedTawbahForCurrentChoice = true;
    _lastOutcomeText =
        'খাঁটি তওবার মাধ্যমে তোমার পাপের বোঝা হালকা হয়েছে এবং নূর বৃদ্ধি পেয়েছে।';
    notifyListeners();
    _persistCurrentProgress();
  }

  void nextLevel() {
    if (levels.isEmpty) return;

    if (_currentLevelIndex < levels.length) {
      _currentLevelIndex += 1;
      if (_currentLevelIndex < levels.length) {
        _currentStage = levels[_currentLevelIndex].stage;
      }
      _lastOutcomeText = null;
      _showShirkWarning = false;
      _canPerformTawbah = false;
      _hasPerformedTawbahForCurrentChoice = false;
      notifyListeners();
      _persistCurrentProgress();
    }
  }

  void restartJourney() {
    final data = _journeyData;
    if (data == null) {
      loadJourney(restoreSaved: false);
      return;
    }
    _resetStatsToStarting(data);
    notifyListeners();
    _persistCurrentProgress();
  }
}
