import 'package:flutter/foundation.dart';
import '../models/journey_node.dart';
import '../services/journey_repository.dart';

class GameController extends ChangeNotifier {
  final JourneyRepository _repository;

  GameController({JourneyRepository? repository})
      : _repository = repository ?? const JourneyRepository();

  bool _isLoading = false;
  String? _errorMessage;
  JourneyData? _journeyData;

  int _currentLevelIndex = 0;
  int _noor = 20;
  int _sin = 0;
  String _currentStage = 'Childhood';
  String? _lastOutcomeText;
  bool _showShirkWarning = false;
  bool _canPerformTawbah = false;
  bool _hasPerformedTawbahForCurrentChoice = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  JourneyData? get journeyData => _journeyData;
  int get currentLevelIndex => _currentLevelIndex;
  int get noor => _noor;
  int get sin => _sin;
  String get currentStage => _currentStage;
  String? get lastOutcomeText => _lastOutcomeText;
  bool get showShirkWarning => _showShirkWarning;
  bool get canPerformTawbah =>
      _canPerformTawbah && !_hasPerformedTawbahForCurrentChoice;
  bool get hasPerformedTawbahForCurrentChoice =>
      _hasPerformedTawbahForCurrentChoice;

  List<JourneyLevel> get levels => _journeyData?.levels ?? const [];

  JourneyLevel? get currentLevel {
    if (levels.isEmpty || _currentLevelIndex >= levels.length) {
      return null;
    }
    return levels[_currentLevelIndex];
  }

  bool get isJourneyCompleted =>
      levels.isNotEmpty && _currentLevelIndex >= levels.length;

  Future<void> loadJourney() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _repository.loadJourneyData();
      _journeyData = data;
      _resetStatsToStarting(data);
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
    _currentStage = data.startingStats.stage;
    _lastOutcomeText = null;
    _showShirkWarning = false;
    _canPerformTawbah = false;
    _hasPerformedTawbahForCurrentChoice = false;
  }

  void selectChoice(JourneyChoice choice) {
    _noor = (_noor + choice.noorDelta).clamp(0, 999);
    _sin = (_sin + choice.sinDelta).clamp(0, 999);
    _lastOutcomeText = choice.outcomeText;
    _showShirkWarning = choice.isShirk;
    _canPerformTawbah = choice.allowTawbah || choice.isShirk;
    _hasPerformedTawbahForCurrentChoice = false;
    notifyListeners();
  }

  void performTawbah() {
    if (!canPerformTawbah) return;

    final sinReduction = (_sin * 0.5).ceil().clamp(5, _sin);
    _sin = (_sin - sinReduction).clamp(0, 999);
    _noor = (_noor + 15).clamp(0, 999);
    _showShirkWarning = false;
    _hasPerformedTawbahForCurrentChoice = true;
    _lastOutcomeText =
        'খাঁটি তওবার মাধ্যমে তোমার পাপের বোঝা হালকা হয়েছে এবং নূর বৃদ্ধি পেয়েছে।';
    notifyListeners();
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
    }
  }

  void restartJourney() {
    final data = _journeyData;
    if (data == null) {
      loadJourney();
      return;
    }
    _resetStatsToStarting(data);
    notifyListeners();
  }
}
