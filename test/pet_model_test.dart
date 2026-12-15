import 'package:flutter_test/flutter_test.dart';
import 'package:digital_pet_state_lab/models/pet_model.dart';

void main() {
  final t = DateTime(2026);
  test('feed boundaries and play energy', () {
    final p = PetModel()..hunger = 5;
    p.feed(t); expect(p.hunger, 0); expect(p.happiness, 30);
    p..hunger = 95..happiness = 95..energy = 5;
    p.feed(t); expect(p.hunger, 85); expect(p.happiness, 100);
    p.play(t); expect(p.energy, 5);
    p.energy = 10; p.play(t); expect(p.energy, 0); expect(p.happiness, 100);
  });
  test('mood boundaries', () {
    final p = PetModel();
    for (final entry in {29: PetMood.unhappy, 30: PetMood.neutral, 70: PetMood.neutral, 71: PetMood.happy}.entries) {
      p.happiness = entry.key; expect(p.mood, entry.value);
    }
  });
  test('continuous win streak resets at 80', () {
    final p = PetModel()..happiness = 81;
    p.evaluate(t); p.happiness = 80; p.evaluate(t.add(const Duration(seconds: 179)));
    expect(p.highSince, isNull); expect(p.outcome, PetOutcome.playing);
    final next = t.add(const Duration(minutes: 4));
    p.happiness = 81; p.evaluate(next);
    p.evaluate(next.add(const Duration(seconds: 179))); expect(p.outcome, PetOutcome.playing);
    p.evaluate(next.add(PetModel.winDuration)); expect(p.outcome, PetOutcome.won);
    final h = p.hunger; p.tick(next); expect(p.hunger, h);
  });
  test('overflow, loss and reset', () {
    final p = PetModel()..hunger = 95..happiness = 30;
    p.tick(t); expect(p.hunger, 100); expect(p.happiness, 30);
    p.tick(t); expect(p.happiness, 10); expect(p.outcome, PetOutcome.lost);
    p.feed(t); expect(p.hunger, 100);
    p.reset(); expect(p.hunger, 50); expect(p.happiness, 50);
    expect(p.energy, 70); expect(p.outcome, PetOutcome.playing); expect(p.highSince, isNull);
  });
  test('pause freezes and clears streak', () {
    final p = PetModel()..happiness = 90;
    p.evaluate(t); p.togglePause(t); p.tick(t);
    expect(p.hunger, 50); expect(p.highSince, isNull);
    p.togglePause(t); expect(p.highSince, t);
  });
}
