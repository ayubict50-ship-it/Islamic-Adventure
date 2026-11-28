import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'state/game_controller.dart';

void main() {
  runApp(const SiratGameApp());
}

class SiratGameApp extends StatefulWidget {
  const SiratGameApp({super.key});

  @override
  State<SiratGameApp> createState() => _SiratGameAppState();
}

class _SiratGameAppState extends State<SiratGameApp> {
  final GameController _controller = GameController();

  @override
  void initState() {
    super.initState();
    _controller.loadJourney(restoreSaved: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: _controller.journeyData?.gameTitle ?? 'Sirat: Path of the Soul',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
            useMaterial3: true,
          ),
          home: HomeScreen(controller: _controller),
        );
      },
    );
  }
}
