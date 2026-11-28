import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const IslamicAdventureApp());
}

class IslamicAdventureApp extends StatelessWidget {
  const IslamicAdventureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sirat: Path of the Soul',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const JourneyScreen(),
    );
  }
}

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key});

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> {
  String gameTitle = 'Sirat: Path of the Soul';
  List<dynamic> stages = [];
  int stageIndex = 0;
  int noor = 50;
  int sinLoad = 0;
  bool needsRepentance = false;
  bool shirkAlert = false;
  String outcomeMessage = 'আপনার যাত্রা শুরু হোক। প্রতিটি সিদ্ধান্ত ভেবে নিন।';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadJourneyData();
  }

  Future<void> _loadJourneyData() async {
    final raw = await rootBundle.loadString('assets/data/journey_levels.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    setState(() {
      gameTitle = data['gameTitle'] as String? ?? gameTitle;
      stages = data['stages'] as List<dynamic>? ?? [];
      loading = false;
    });
  }

  void _selectChoice(Map<String, dynamic> choice) {
    final noorDelta = choice['noorDelta'] as int? ?? 0;
    final sinDelta = choice['sinDelta'] as int? ?? 0;
    final reqRepentance = choice['requiresRepentance'] as bool? ?? false;
    final isShirk = choice['isShirkWarning'] as bool? ?? false;
    final outcome = choice['outcome'] as String? ?? '';

    setState(() {
      noor = (noor + noorDelta).clamp(0, 100);
      sinLoad = (sinLoad + sinDelta).clamp(0, 100);
      needsRepentance = reqRepentance;
      shirkAlert = isShirk;
      outcomeMessage = outcome;
      if (!reqRepentance && stageIndex + 1 < stages.length) {
        stageIndex += 1;
      }
    });
  }

  void _repent() {
    setState(() {
      noor = (noor + 15).clamp(0, 100);
      sinLoad = (sinLoad - 20).clamp(0, 100);
      needsRepentance = false;
      shirkAlert = false;
      outcomeMessage = 'তওবা ও তাওহিদের পথে ফিরে এসেছেন। পরবর্তী ধাপে এগোন।';
      if (stageIndex + 1 < stages.length) {
        stageIndex += 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final currentStage = stages[stageIndex] as Map<String, dynamic>;
    final choices = currentStage['choices'] as List<dynamic>? ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(gameTitle)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('নূর: $noor/100', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('পাপের বোঝা: $sinLoad/100', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              currentStage['stageName'] as String? ?? '',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              currentStage['temptationTitle'] as String? ?? '',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(currentStage['narrative'] as String? ?? ''),
            const SizedBox(height: 8),
            Text(
              'রেফারেন্স: ${currentStage['reference'] as String? ?? ''}',
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
            const Divider(height: 24),
            Text(
              outcomeMessage,
              style: TextStyle(
                color: shirkAlert ? Colors.red : Colors.teal.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            if (needsRepentance)
              ElevatedButton(
                onPressed: _repent,
                child: const Text('খাঁটি তওবা করে সামনে এগোন'),
              )
            else
              ...choices.map((item) {
                final c = item as Map<String, dynamic>;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton(
                    onPressed: () => _selectChoice(c),
                    child: Text(c['text'] as String? ?? ''),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

