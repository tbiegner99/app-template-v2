import 'package:material_ui/material_ui.dart';
import '../typography/typography.dart';
import 'package:phone_form_field/phone_form_field.dart';

/// A phone number input with an integrated country picker, live formatting,
/// and libphonenumber-backed validation (via `phone_numbers_parser`).
///
/// [onChanged] receives the parsed [PhoneNumber] (or `null` while the field
/// is empty/unparseable). Use `phoneNumber.international` to get a
/// normalized E.164 string (e.g. `+15551234567`, no spaces) suitable for
/// submission to the backend, which validates in that exact format.
class PhoneInput extends StatelessWidget {
  final ValueChanged<PhoneNumber?> onChanged;
  final PhoneNumber? initialValue;
  final String label;
  final String invalidText;
  final String defaultCountry;
  final Key? fieldKey;

  /// Optional validator plugged into an ancestor [Form]'s validation
  /// pipeline (e.g. for a "required" check), in addition to the built-in
  /// format validation surfaced via [invalidText].
  final FormFieldValidator<PhoneNumber?>? validator;

  const PhoneInput({
    super.key,
    required this.onChanged,
    required this.label,
    required this.invalidText,
    this.initialValue,
    this.defaultCountry = 'US',
    this.fieldKey,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return FormField<PhoneNumber?>(
      initialValue: initialValue,
      validator: validator,
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PhoneFormField(
              key: fieldKey,
              initialValue: initialValue ?? PhoneNumber(isoCode: IsoCode.values.byName(defaultCountry), nsn: ''),
              validator: PhoneValidator.valid(context, errorText: invalidText),
              onChanged: (phone) {
                state.didChange(phone);
                onChanged(phone);
              },
              decoration: InputDecoration(labelText: label),
            ),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 8),
                child: BodySmall(
                  rawText: state.errorText!,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
          ],
        );
      },
    );
  }
}
