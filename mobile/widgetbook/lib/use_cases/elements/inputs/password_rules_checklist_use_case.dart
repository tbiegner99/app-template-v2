import 'package:material_ui/material_ui.dart';
import 'package:__SLUG__/components/elements/inputs/PasswordRulesChecklist.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: PasswordRulesChecklist)
Widget passwordRulesChecklistDefault(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: PasswordRulesChecklist(
      password: context.knobs.string(label: 'Password', initialValue: 'Pass1'),
    ),
  );
}
