import 'package:material_ui/material_ui.dart';
import 'package:__SLUG__/components/elements/inputs/PasswordInput.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: PasswordInput)
Widget passwordInputDefault(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: PasswordInput(
      labelText: context.knobs.string(label: 'Label', initialValue: 'Password'),
    ),
  );
}

@widgetbook.UseCase(name: 'Error state', type: PasswordInput)
Widget passwordInputError(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: Form(
      autovalidateMode: AutovalidateMode.always,
      child: PasswordInput(
        labelText: 'Password',
        value: '',
        validator: (_) => context.knobs.string(label: 'Error message', initialValue: 'This field is required'),
      ),
    ),
  );
}
