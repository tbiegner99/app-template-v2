import 'package:material_ui/material_ui.dart';
import 'package:__SLUG__/components/wizard/wizard_scaffold.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: WizardScaffold)
Widget wizardScaffoldDefault(BuildContext context) {
  return WizardScaffold<void>(
    title: 'Example wizard',
    state: null,
    onSave: () async {},
    steps: [
      WizardStep<void>(
        key: 'one',
        label: 'One',
        isValid: (_) => true,
        builder: (context) => const Center(child: Text('Step one')),
      ),
      WizardStep<void>(
        key: 'two',
        label: 'Two',
        isValid: (_) => true,
        builder: (context) => const Center(child: Text('Step two')),
      ),
    ],
  );
}
