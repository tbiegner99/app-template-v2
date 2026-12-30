import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:__SLUG__/components/wizard/wizard_scaffold.dart';

void main() {
  Widget buildWizard({
    required bool step1Valid,
    required VoidCallback onCancel,
    required Future<void> Function() onSave,
  }) {
    return MaterialApp(
      home: WizardScaffold<void>(
        title: 'Test wizard',
        state: null,
        onCancel: onCancel,
        onSave: onSave,
        steps: [
          WizardStep<void>(
            key: 'one',
            label: 'One',
            isValid: (_) => step1Valid,
            builder: (context) => const Text('Step one content'),
          ),
          WizardStep<void>(
            key: 'two',
            label: 'Two',
            isValid: (_) => true,
            builder: (context) => const Text('Step two content'),
          ),
        ],
      ),
    );
  }

  testWidgets('shows the first step and title', (tester) async {
    await tester.pumpWidget(buildWizard(step1Valid: true, onCancel: () {}, onSave: () async {}));

    expect(find.text('Test wizard'), findsOneWidget);
    expect(find.text('Step one content'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('Continue is disabled while the current step is invalid', (tester) async {
    await tester.pumpWidget(buildWizard(step1Valid: false, onCancel: () {}, onSave: () async {}));

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('Continue advances to the next step and shows Save on the last step', (tester) async {
    await tester.pumpWidget(buildWizard(step1Valid: true, onCancel: () {}, onSave: () async {}));

    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(find.text('Step two content'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('Back on the first step invokes onCancel', (tester) async {
    var cancelled = false;
    await tester.pumpWidget(buildWizard(step1Valid: true, onCancel: () => cancelled = true, onSave: () async {}));

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();

    expect(cancelled, isTrue);
  });

  testWidgets('Save on the last step invokes onSave', (tester) async {
    var saved = false;
    await tester.pumpWidget(buildWizard(
      step1Valid: true,
      onCancel: () {},
      onSave: () async {
        saved = true;
      },
    ));

    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(saved, isTrue);
  });
}
