import 'package:flutter/material.dart';
import '../models/journey_node.dart';
import '../state/game_controller.dart';
import '../widgets/noor_sin_meter.dart';
import 'summary_screen.dart';

class JourneyScreen extends StatefulWidget {
  final GameController controller;

  const JourneyScreen({
    super.key,
    required this.controller,
  });

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> {
  bool _navigatedToSummary = false;

  void _onControllerChanged() {
    if (!mounted) return;

    if (widget.controller.isJourneyCompleted && !_navigatedToSummary) {
      _navigatedToSummary = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => SummaryScreen(controller: widget.controller),
          ),
        );
      });
    } else if (!widget.controller.isJourneyCompleted) {
      _navigatedToSummary = false;
    }

    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final JourneyLevel? level = controller.currentLevel;
    final theme = Theme.of(context);

    if (controller.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (level == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('যাত্রা')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(controller.errorMessage ?? 'কোনো ধাপ পাওয়া যায়নি।'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: controller.loadJourney,
                  child: const Text('আবার চেষ্টা করুন'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final hasChosen = controller.lastOutcomeText != null;
    final shirkMessage = controller.journeyData?.shirkWarningMessage.isNotEmpty == true
        ? controller.journeyData!.shirkWarningMessage
        : 'শিরক মারাত্মক গুনাহ; জীবিত থাকাকালীন খাঁটি তওবার মাধ্যমে আল্লাহর কাছে ফিরে আসুন।';

    return Scaffold(
      appBar: AppBar(
        title: Text('${level.stage} — ধাপ ${controller.currentLevelIndex + 1}/${controller.levels.length}'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NoorSinMeter(
                noor: controller.noor,
                sin: controller.sin,
                stage: controller.currentStage,
              ),
              const SizedBox(height: 16),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        level.narrative,
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                      ),
                      if (level.reference.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            level.reference,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'আপনার সিদ্ধান্ত বেছে নিন:',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...level.choices.map(
                (choice) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton(
                    onPressed: () => controller.selectChoice(choice),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(14),
                      alignment: Alignment.centerLeft,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      choice.text,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
              ),
              if (controller.showShirkWarning) ...[
                const SizedBox(height: 8),
                Card(
                  color: Colors.red.withValues(alpha: 0.12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.redAccent),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.gpp_bad_outlined, color: Colors.redAccent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            shirkMessage,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.red.shade900,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (hasChosen) ...[
                const SizedBox(height: 12),
                Card(
                  color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          controller.lastOutcomeText!,
                          style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                        ),
                        if (controller.canPerformTawbah) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: controller.performTawbah,
                            icon: const Icon(Icons.self_improvement),
                            label: const Text('তওবা করুন (পাপ কমান ও নূর বাড়ান)'),
                          ),
                        ],
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: controller.nextLevel,
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('পরবর্তী ধাপে যান'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
