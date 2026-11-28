import 'package:flutter/material.dart';
import '../state/game_controller.dart';
import 'journey_screen.dart';
import 'summary_screen.dart';

class HomeScreen extends StatelessWidget {
  final GameController controller;

  const HomeScreen({
    super.key,
    required this.controller,
  });

  void _openJourney(BuildContext context, {required bool continueSaved}) {
    if (continueSaved) {
      controller.loadJourney(restoreSaved: true).then((_) {
        if (!context.mounted) return;
        final targetScreen = controller.isJourneyCompleted
            ? SummaryScreen(controller: controller)
            : JourneyScreen(controller: controller);
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => targetScreen),
        );
      });
      return;
    }

    controller.restartJourney();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => JourneyScreen(controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = controller.journeyData?.gameTitle ?? 'Sirat: Path of the Soul';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(
                Icons.nights_stay_outlined,
                size: 72,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'শৈশব, যৌবন ও পরকালের ধাপে প্রতিটি সিদ্ধান্তে আপনার নূর বাড়বে বা পাপের বোঝা যুক্ত হবে। '
                'ভুল হলে তওবার সুযোগ রয়েছে, আর শিরক থেকে সর্বদা সতর্ক থাকতে হবে।',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 20),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• নূর ও পাপ: সৎ ও হালাল সিদ্ধান্তে নূর বাড়ে।'),
                      const SizedBox(height: 8),
                      const Text('• শিরক সতর্কতা: শিরক মারাত্মক গুনাহ; তাওহিদে অটল থাকুন।'),
                      const SizedBox(height: 8),
                      const Text('• তওবা: ভুল হলে খাঁটি তওবার মাধ্যমে ফিরে আসার সুযোগ রয়েছে।'),
                      const SizedBox(height: 12),
                      Text(
                        'সর্বোচ্চ নূর রেকর্ড: ${controller.bestNoor}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (controller.hasSavedProgress) ...[
                OutlinedButton.icon(
                  onPressed: () => _openJourney(context, continueSaved: true),
                  icon: const Icon(Icons.play_circle_outline),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'সেভ করা যাত্রা চালিয়ে যান',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              FilledButton.icon(
                onPressed: () => _openJourney(context, continueSaved: false),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'নতুন যাত্রা শুরু করুন',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
