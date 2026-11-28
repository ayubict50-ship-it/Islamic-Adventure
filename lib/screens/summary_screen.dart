import 'package:flutter/material.dart';
import '../state/game_controller.dart';
import '../widgets/noor_sin_meter.dart';

class SummaryScreen extends StatelessWidget {
  final GameController controller;

  const SummaryScreen({
    super.key,
    required this.controller,
  });

  String _reflectionMessage(int noor, int sin) {
    if (noor >= sin && noor >= 35) {
      return 'আলহামদুলিল্লাহ! আপনার যাত্রায় নূরের পাল্লা ভারী রয়েছে। এই কল্যাণ ও আত্মসচেতনতা ধরে রাখুন।';
    }
    if (sin > noor) {
      return 'যাত্রায় গুনাহের প্রভাব স্পষ্ট হয়েছে। তবুও আল্লাহর রহমত থেকে নিরাশ হবেন না—খাঁটি তওবা ও নেক আমল দিয়ে নতুন শুরু করুন।';
    }
    return 'আপনার যাত্রায় নূর ও পাপের মাঝামাঝি অবস্থান দেখা যাচ্ছে। আরও সৎকর্ম ও তাওহিদের পথে দৃঢ়তা বাড়ান।';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final noor = controller.noor;
    final sin = controller.sin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('যাত্রার সারসংক্ষেপ'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'আত্মসমালোচনা (মুহাসাবা)',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              NoorSinMeter(
                noor: noor,
                sin: sin,
                stage: 'Completed',
              ),
              const SizedBox(height: 12),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'সর্বোচ্চ নূর রেকর্ড:',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${controller.bestNoor}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _reflectionMessage(noor, sin),
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                ),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () {
                  controller.restartJourney();
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                icon: const Icon(Icons.replay),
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
