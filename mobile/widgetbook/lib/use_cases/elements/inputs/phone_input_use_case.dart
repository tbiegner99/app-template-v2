import 'package:material_ui/material_ui.dart';
import 'package:__SLUG__/components/elements/inputs/PhoneInput.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: PhoneInput)
Widget phoneInputDefault(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: PhoneInput(
      label: context.knobs.string(label: 'Label', initialValue: 'Phone Number'),
      invalidText: 'Enter a valid phone number.',
      defaultCountry: context.knobs.string(label: 'Default country', initialValue: 'US'),
      onChanged: (_) {},
    ),
  );
}
