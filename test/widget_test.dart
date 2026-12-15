import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:digital_pet_state_lab/main.dart';
void main() {
  testWidgets('care controls update the screen', (tester) async {
    await tester.pumpWidget(const PetApp());
    expect(find.text('Pip • neutral'), findsOneWidget);
    await tester.tap(find.text('Feed'));
    await tester.pump();
    expect(find.text('Hunger  40 / 100'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
