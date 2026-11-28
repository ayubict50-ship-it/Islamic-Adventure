import 'package:flutter/material.dart';
import '../state/game_controller.dart';
import 'journey_screen.dart';

class HomeScreen extends StatelessWidget {
  final GameController controller;

  const HomeScreen({
    super.key,
    required this.controller,
  });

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
              const SizedBox(height: 24),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('• নূর ও পাপ: সৎ ও হালাল সিদ্ধান্তে নূর বাড়ে।'),
                      SizedBox(height: 8),
                      Text('• শিরক সতর্কতা: শিরক মারাত্মক গুনাহ; তাওহিদে অটল থাকুন।'),
                      SizedBox(height: 8),
                      Text('• তওবা: ভুল হলে খাঁটি তওবার মাধ্যমে ফিরে আসার সুযোগ রয়েছে।'),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () {
                  controller.restartJourney();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => JourneyScreen(controller: controller),
                    ),
                  );
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'যাত্রা শুরু করুন',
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
