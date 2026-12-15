enum PetMood { unhappy, neutral, happy }
enum PetOutcome { playing, won, lost }

class PetModel {
  static const hungerInterval = Duration(seconds: 30);
  static const winDuration = Duration(minutes: 3);
  String name = 'Pip';
  int happiness = 50, hunger = 50, energy = 70;
  bool paused = false;
  PetOutcome outcome = PetOutcome.playing;
  DateTime? highSince;
  bool get active => !paused && outcome == PetOutcome.playing;
  PetMood get mood => happiness > 70 ? PetMood.happy : happiness >= 30 ? PetMood.neutral : PetMood.unhappy;
  int bound(int n) => n.clamp(0, 100).toInt();
  void evaluate(DateTime now) {
    if (!active) return;
    if (hunger == 100 && happiness <= 10) {
      outcome = PetOutcome.lost;
      highSince = null;
    } else if (happiness <= 80) {
      highSince = null;
    } else {
      highSince ??= now;
      if (now.difference(highSince!) >= winDuration) outcome = PetOutcome.won;
    }
  }
  void feed(DateTime now) {
    if (!active) return;
    hunger = bound(hunger - 10);
    happiness = bound(happiness + (hunger < 30 ? -20 : 10));
    evaluate(now);
  }
  void play(DateTime now) {
    if (!active) return;
    if (energy < 10) { evaluate(now); return; }
    happiness = bound(happiness + 10);
    hunger = bound(hunger + 5);
    energy = bound(energy - 10);
    evaluate(now);
  }
  void rest(DateTime now) {
    if (!active) return;
    energy = bound(energy + 20);
    happiness = bound(happiness + 2);
    hunger = bound(hunger + 5);
    evaluate(now);
  }
  void tick(DateTime now) {
    if (!active) return;
    if (hunger == 100) happiness = bound(happiness - 20);
    hunger = bound(hunger + 5);
    evaluate(now);
  }
  void togglePause(DateTime now) {
    if (outcome != PetOutcome.playing) return;
    paused = !paused;
    highSince = null;
    if (!paused) evaluate(now);
  }
  void reset() {
    happiness = 50; hunger = 50; energy = 70;
    paused = false; outcome = PetOutcome.playing; highSince = null;
  }
}
