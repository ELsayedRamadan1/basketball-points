import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:projects_tharwat_samy/score_cubit.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Basketball Points',
      theme: ThemeData.dark().copyWith(
        textTheme: GoogleFonts.orbitronTextTheme(ThemeData.dark().textTheme),
        primaryColor: Colors.orange,
      ),
      home: BlocProvider(
        create: (_) => ScoreCubit(),
        child: const ScorePage(),
      ),
    );
  }
}

class ScorePage extends StatefulWidget {
  const ScorePage({super.key});
  @override
  State<ScorePage> createState() => _ScorePageState();
}

class _ScorePageState extends State<ScorePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _scaleAnim = Tween<double>(begin: 1, end: 1.3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  void triggerAnimation() {
    _controller.forward().then((_) => _controller.reverse());
  }

  Widget teamCard(String name, int score, VoidCallback on1, VoidCallback on2, VoidCallback on3) {
    return Expanded(
      child: Card(
        color: Colors.black54,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 8,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.orange)),
              const SizedBox(height: 10),
              ScaleTransition(
                scale: _scaleAnim,
                child: Text('$score', style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _scoreBtn("+1", on1)),
                  const SizedBox(width: 8),
                  Expanded(child: _scoreBtn("+2", on2)),
                  const SizedBox(width: 8),
                  Expanded(child: _scoreBtn("+3", on3)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _scoreBtn(String text, VoidCallback onTap) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: () {
        onTap();
        triggerAnimation();
      },
      child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ScoreCubit>();
    return Scaffold(
      appBar: AppBar(
        title: AnimatedTextKit(
          animatedTexts: [
            ColorizeAnimatedText(
              '🏀 Basketball Points',
              textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              colors: [Colors.orange, Colors.white, Colors.deepOrange],
            ),
          ],
          isRepeatingAnimation: true,
        ),
        centerTitle: true,
        actions: [
          IconButton(onPressed: cubit.reset, icon: const Icon(Icons.refresh)),
          IconButton(onPressed: cubit.undo, icon: const Icon(Icons.undo)),
        ],
      ),
      body: BlocBuilder<ScoreCubit, ScoreState>(
        builder: (context, state) {
          return Column(
            children: [
              const SizedBox(height: 20),
              Row(
                children: [
                  teamCard(
                    "Team A",
                    state.teamA,
                        () => cubit.addPointsA(1),
                        () => cubit.addPointsA(2),
                        () => cubit.addPointsA(3),
                  ),
                  teamCard(
                    "Team B",
                    state.teamB,
                        () => cubit.addPointsB(1),
                        () => cubit.addPointsB(2),
                        () => cubit.addPointsB(3),
                  ),
                ],
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  "فرق النقاط: ${state.teamA - state.teamB}",
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.orange),
                ),
              )
            ],
          );
        },
      ),
    );
  }
}
