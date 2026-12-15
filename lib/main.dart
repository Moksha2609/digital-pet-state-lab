import 'dart:async';
import 'package:flutter/material.dart';
import 'models/pet_model.dart';

void main() => runApp(const PetApp());

class PetApp extends StatelessWidget {
  const PetApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff356958)), useMaterial3: true),
    home: const PetScreen(),
  );
}

class PetScreen extends StatefulWidget {
  const PetScreen({super.key});
  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  final pet = PetModel();
  final nameController = TextEditingController(text: 'Pip');
  Timer? hungerTimer, winTimer;
  DateTime? scheduledSince;
  bool reaction = false;
  Timer? reactionTimer;

  @override
  void initState() {
    super.initState();
    startHunger();
  }

  void startHunger() {
    hungerTimer?.cancel();
    hungerTimer = Timer.periodic(PetModel.hungerInterval, (_) {
      if (!mounted) return;
      change(() => pet.tick(DateTime.now()));
    });
  }

  void syncTimers() {
    if (!pet.active) {
      hungerTimer?.cancel(); hungerTimer = null;
      winTimer?.cancel(); winTimer = null; scheduledSince = null;
      return;
    }
    if (hungerTimer == null) startHunger();
    if (pet.highSince != scheduledSince) {
      winTimer?.cancel(); winTimer = null;
      scheduledSince = pet.highSince;
      if (scheduledSince != null) {
        final remaining = PetModel.winDuration - DateTime.now().difference(scheduledSince!);
        winTimer = Timer(remaining.isNegative ? Duration.zero : remaining, () {
          if (mounted) change(() => pet.evaluate(DateTime.now()));
        });
      }
    }
  }

  void change(VoidCallback action, {bool bounce = false}) {
    if (!mounted) return;
    setState(() { action(); if (bounce) reaction = true; });
    syncTimers();
    if (bounce) {
      reactionTimer?.cancel();
      reactionTimer = Timer(const Duration(milliseconds: 180), () {
        if (mounted) setState(() => reaction = false);
      });
    }
  }

  void reset() {
    hungerTimer?.cancel(); hungerTimer = null;
    winTimer?.cancel(); winTimer = null; scheduledSince = null;
    reactionTimer?.cancel();
    change(() { pet.reset(); reaction = false; });
  }

  @override
  void dispose() {
    hungerTimer?.cancel(); winTimer?.cancel(); reactionTimer?.cancel();
    nameController.dispose();
    super.dispose();
  }

  Color get moodColor => switch (pet.mood) {
    PetMood.happy => Colors.green,
    PetMood.neutral => Colors.yellow,
    PetMood.unhappy => Colors.red,
  };
  String get message {
    if (pet.outcome == PetOutcome.won) return 'You win! Best day ever!';
    if (pet.outcome == PetOutcome.lost) return 'Game over. I need a fresh start.';
    if (pet.paused) return 'Taking a break.';
    if (pet.hunger > 80) return 'I could use a meal!';
    if (pet.energy < 20) return 'Time for a nap.';
    if (pet.happiness < 30) return 'Play with me?';
    return "Hi, I’m ${pet.name}!";
  }

  Widget meter(String label, int value, bool reduced) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$label  $value / 100', style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 5),
      Semantics(label: label, value: '$value out of 100', child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: value / 100),
          duration: reduced ? Duration.zero : const Duration(milliseconds: 350),
          builder: (_, v, _) => LinearProgressIndicator(value: v, minHeight: 9, borderRadius: BorderRadius.circular(8)),
        ),
      )),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.of(context).disableAnimations;
    final duration = reduced ? Duration.zero : const Duration(milliseconds: 180);
    final scale = switch (pet.mood) { PetMood.happy => 1.06, PetMood.neutral => 1.0, PetMood.unhappy => 0.94 };
    return Scaffold(
      appBar: AppBar(title: const Text('Pip’s Pet Studio'), centerTitle: true),
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Text('DIGITAL PET LAB', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
            AnimatedScale(scale: scale * (reaction ? 1.04 : 1), duration: duration,
              child: ColorFiltered(colorFilter: ColorFilter.mode(moodColor, BlendMode.modulate),
                child: Image.asset('assets/pet.png', height: 155, semanticLabel: 'Pet portrait'))),
            Text('${pet.name} • ${pet.mood.name}', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Semantics(liveRegion: true, child: AnimatedSwitcher(duration: duration,
              child: Text(message, key: ValueKey(message), textAlign: TextAlign.center))),
          ]))),
          const SizedBox(height: 12),
          meter('Happiness', pet.happiness, reduced),
          meter('Hunger', pet.hunger, reduced),
          meter('Energy', pet.energy, reduced),
          if (pet.highSince != null && pet.active) const Text('High happiness streak in progress'),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton.icon(onPressed: pet.active ? () => change(() => pet.feed(DateTime.now()), bounce: true) : null, icon: const Icon(Icons.restaurant), label: const Text('Feed')),
            FilledButton.icon(onPressed: pet.active && pet.energy >= 10 ? () => change(() => pet.play(DateTime.now()), bounce: true) : null, icon: const Icon(Icons.sports_tennis), label: const Text('Play')),
            OutlinedButton.icon(onPressed: pet.active ? () => change(() => pet.rest(DateTime.now()), bounce: true) : null, icon: const Icon(Icons.bedtime), label: const Text('Rest')),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: [
            OutlinedButton(onPressed: pet.outcome == PetOutcome.playing ? () => change(() => pet.togglePause(DateTime.now())) : null, child: Text(pet.paused ? 'Resume' : 'Pause')),
            OutlinedButton(onPressed: reset, child: const Text('Restart')),
          ]),
          const SizedBox(height: 16),
          TextField(controller: nameController, maxLength: 24, decoration: const InputDecoration(labelText: 'Pet name', border: OutlineInputBorder())),
          FilledButton(onPressed: () { final name = nameController.text.trim(); if (name.isNotEmpty) change(() => pet.name = name); }, child: const Text('Confirm name')),
        ]),
      ))),
    );
  }
}

