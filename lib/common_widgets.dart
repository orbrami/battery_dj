import 'package:flutter/material.dart';

class GlowCard extends StatelessWidget {
  final Widget child;
  const GlowCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurpleAccent.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: child,
    );
  }
}

class QuickStartCard extends StatelessWidget {
  const QuickStartCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      child: Column(
        children: [
          const Icon(Icons.play_circle_fill, size: 60, color: Colors.deepPurpleAccent),
          const SizedBox(height: 16),
          const Text(
            "Start New Session",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "How long do you need your headphones to last?",
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              backgroundColor: Colors.deepPurpleAccent,
            ),
            child: const Text("Start Now", style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }
}

class MadeByOrBramiCredit extends StatelessWidget {
  const MadeByOrBramiCredit({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        "Made By Or Brami",
        style: TextStyle(
          color: Colors.grey,
          fontSize: 14,
        ),
      ),
    );
  }
}