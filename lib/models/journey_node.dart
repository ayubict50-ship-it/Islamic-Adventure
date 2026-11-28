class JourneyChoice {
  final String id;
  final String text;
  final int noorDelta;
  final int sinDelta;
  final bool isShirk;
  final bool allowTawbah;
  final String outcomeText;

  const JourneyChoice({
    required this.id,
    required this.text,
    required this.noorDelta,
    required this.sinDelta,
    required this.isShirk,
    required this.allowTawbah,
    required this.outcomeText,
  });

  factory JourneyChoice.fromJson(Map<String, dynamic> json) {
    return JourneyChoice(
      id: (json['id'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
      noorDelta: (json['noor_delta'] as num?)?.toInt() ?? 0,
      sinDelta: (json['sin_delta'] as num?)?.toInt() ?? 0,
      isShirk: (json['is_shirk'] as bool?) ?? false,
      allowTawbah: (json['allow_tawbah'] as bool?) ?? false,
      outcomeText: (json['outcome_text'] ?? '').toString(),
    );
  }
}

class JourneyLevel {
  final String id;
  final String stage;
  final String title;
  final String narrative;
  final String reference;
  final List<JourneyChoice> choices;

  const JourneyLevel({
    required this.id,
    required this.stage,
    required this.title,
    required this.narrative,
    required this.reference,
    required this.choices,
  });

  factory JourneyLevel.fromJson(Map<String, dynamic> json) {
    final rawChoices = (json['choices'] as List<dynamic>?) ?? const [];
    return JourneyLevel(
      id: (json['id'] ?? '').toString(),
      stage: (json['stage'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      narrative: (json['narrative'] ?? '').toString(),
      reference: (json['reference'] ?? '').toString(),
      choices: rawChoices
          .whereType>()
          .map(JourneyChoice.fromJson)
          .toList(),
    );
  }
}

class StartingStats {
  final int noor;
  final int sin;
  final String stage;

  const StartingStats({
    required this.noor,
    required this.sin,
    required this.stage,
  });

  factory StartingStats.fromJson(Map<String, dynamic> json) {
    return StartingStats(
      noor: (json['noor'] as num?)?.toInt() ?? 20,
      sin: (json['sin'] as num?)?.toInt() ?? 0,
      stage: (json['stage'] ?? 'Childhood').toString(),
    );
  }
}

class JourneyData {
  final String gameTitle;
  final StartingStats startingStats;
  final String shirkWarningMessage;
  final List<JourneyLevel> levels;

  const JourneyData({
    required this.gameTitle,
    required this.startingStats,
    required this.shirkWarningMessage,
    required this.levels,
  });

  factory JourneyData.fromJson(Map<String, dynamic> json) {
    final rawLevels = (json['levels'] as List<dynamic>?) ?? const [];
    final shirkRule = (json['shirk_rule'] as Map<String, dynamic>?) ?? const {};
    final startStats =
        (json['starting_stats'] as Map<String, dynamic>?) ?? const {};

    return JourneyData(
      gameTitle: (json['game_title'] ?? 'Sirat: Path of the Soul').toString(),
      startingStats: StartingStats.fromJson(startStats),
      shirkWarningMessage: (shirkRule['message'] ?? '').toString(),
      levels: rawLevels
          .whereType>()
          .map(JourneyLevel.fromJson)
          .toList(),
    );
  }
}
