class JourneyChoice {
  final String text;
  final int noorDelta;
  final int sinDelta;
  final String outcomeText;
  final bool isShirk;
  final bool allowTawbah;

  const JourneyChoice({
    required this.text,
    required this.noorDelta,
    required this.sinDelta,
    required this.outcomeText,
    this.isShirk = false,
    this.allowTawbah = false,
  });

  factory JourneyChoice.fromJson(Map<String, dynamic> json) {
    return JourneyChoice(
      text: (json['text'] ?? '').toString(),
      noorDelta: (json['noorDelta'] as num?)?.toInt() ?? 0,
      sinDelta: (json['sinDelta'] as num?)?.toInt() ?? 0,
      outcomeText: (json['outcomeText'] ?? '').toString(),
      isShirk: json['isShirk'] == true,
      allowTawbah: json['allowTawbah'] == true,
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
    final rawChoices = json['choices'];
    final List<JourneyChoice> parsedChoices = rawChoices is List
        ? rawChoices
            .whereType()
            .map(
              (item) => JourneyChoice.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList()
        : const <JourneyChoice>[];

    return JourneyLevel(
      id: (json['id'] ?? '').toString(),
      stage: (json['stage'] ?? 'Childhood').toString(),
      title: (json['title'] ?? '').toString(),
      narrative: (json['narrative'] ?? '').toString(),
      reference: (json['reference'] ?? '').toString(),
      choices: parsedChoices,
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
  final String shirkWarningMessage;
  final StartingStats startingStats;
  final List<JourneyLevel> levels;

  const JourneyData({
    required this.gameTitle,
    required this.shirkWarningMessage,
    required this.startingStats,
    required this.levels,
  });

  factory JourneyData.fromJson(Map<String, dynamic> json) {
    final rawLevels = json['levels'];
    final List<JourneyLevel> parsedLevels = rawLevels is List
        ? rawLevels
            .whereType()
            .map(
              (item) => JourneyLevel.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList()
        : const <JourneyLevel>[];

    final rawStats = json['startingStats'];
    final StartingStats parsedStats = rawStats is Map
        ? StartingStats.fromJson(Map<String, dynamic>.from(rawStats))
        : const StartingStats(noor: 20, sin: 0, stage: 'Childhood');

    return JourneyData(
      gameTitle: (json['gameTitle'] ?? 'Sirat: Path of the Soul').toString(),
      shirkWarningMessage: (json['shirkWarningMessage'] ??
              'সতর্কবার্তা: শিরক থেকে দূরে থাকুন এবং তাওহিদে অটল থাকুন।')
          .toString(),
      startingStats: parsedStats,
      levels: parsedLevels,
    );
  }
}
