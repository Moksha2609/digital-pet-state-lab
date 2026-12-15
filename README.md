# Digital Pet State Lab

A solo Flutter implementation of Activity 07. The project uses local widget state and a separate, deterministic pet rules model. The solo scope replaces the two-team workflow, so cross-team reviews and team PR evidence are unavailable.

## Pathway and features

Graduate-level scope was selected to cover the core and three advanced features.

| Feature | Learning outcome | Evidence |
| --- | --- | --- |
| Energy | Bound related state during actions | lib/models/pet_model.dart and pet_model_test.dart |
| Session controls | Cancel and restart timers on pause, resume and reset | PetScreen and pause test |
| Visual polish | Derive tint, size, speech and animated meters from state; honor reduced motion | lib/main.dart and widget_test.dart |

## Rules

Initial happiness 50, hunger 50, energy 70. Feed reduces hunger by 10 and adds 10 happiness, or subtracts 20 happiness when resulting hunger is below 30. Play costs 10 energy, adds 10 happiness and 5 hunger. Rest adds 20 energy, 2 happiness and 5 hunger. Values are clamped to 0–100. A 30-second tick adds 5 hunger. A tick at 100 hunger subtracts 20 happiness. Hunger 100 and happiness at most 10 ends the session. Happiness strictly above 80 for three continuous minutes wins. Pausing clears the streak and freezes care. Restart restores meters and timers while retaining the name.

## Architecture

PetModel owns rules and accepts a supplied clock time for deterministic tests. The screen owns timers, the text controller, and rendering. This keeps tests fast at the cost of explicit timer synchronization after each change. Timers stop on disposal and terminal outcomes.

## Setup and checks

Install Flutter and Android SDK, then run:

    flutter pub get
    flutter analyze
    flutter test
    flutter run
    flutter build apk --release

The release output is build/app/outputs/flutter-apk/app-release.apk. The generated Android configuration uses debug signing for classroom installation. Install on a connected device with adb install -r followed by the APK path.

## Test evidence

Automated model tests cover feed and energy bounds, mood thresholds 29/30/70/71, the 179-second cancellation and fresh three-minute win, overflow, loss, reset and pause. The widget test checks the feed interaction. Run the commands above to reproduce. The release APK installed and launched on emulator-5554. Tapping Feed changed hunger from 50 to 40 and happiness from 50 to 60. See [the emulator screenshot](screenshots/pet-feed.png).

## Asset

assets/pet.png is an original grayscale dog illustration drawn for this project using geometric shapes. It is released under CC0 1.0. ColorFiltered applies the mood tint. Mood text remains visible for users who cannot distinguish colors.

## Solo work

One developer implemented the rules, interface and tests. No cross-team reviews or pull requests were performed. Repository URL and issue links can be added when a remote is created.

## Verification results

Flutter analyze passed with no issues. Flutter test passed all six tests on December 15, 2026.


Repository: https://github.com/Moksha2609/digital-pet-state-lab

## Boundary evidence

| Scenario | Verified result | Evidence |
| --- | --- | --- |
| Feed at hunger 5 and 95 | Hunger becomes 0 and 85, with the low-hunger penalty applied at 0 | Model test |
| Play at energy 5 and 10 | At 5 the action is ignored, at 10 energy reaches 0 | Model test |
| Happiness 29, 30, 70, 71 | Unhappy, neutral, neutral, happy | Model test |
| Drop to 80 at 2:59 | Streak clears and no win occurs | Model test |
| New streak reaches 3:00 | Win occurs and later ticks leave meters unchanged | Model test |
| Hunger 95 to 100, then overflow | First tick preserves happiness, second subtracts 20 | Model test |
| Hunger 100 and happiness 10 | Loss freezes care until restart | Model test |
| Reset and pause | Reset restores meters and outcome, pause freezes ticks and clears the streak | Model test |
| Screen disposal | Widget test unmounts the screen and releases its timers | Widget test |
| Feed on Android | Happiness 50 to 60, hunger 50 to 40 | [Emulator screenshot](screenshots/pet-feed.png) |

Reduced-motion behavior is implemented using the device accessibility setting. A separate on-device reduced-motion demonstration remains unrecorded.
