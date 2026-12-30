import 'package:material_ui/material_ui.dart';
import 'package:__SLUG__/components/elements/inputs/duration_wheel_picker.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// 055-adjust-time-selection — hours and minutes wheels with a 15 minute step and no maximum.
@widgetbook.UseCase(name: 'Default', type: DurationWheelPicker)
Widget durationWheelPickerDefault(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: DurationWheelPicker(
      intervalMinutes: context.knobs.int.slider(label: 'Minute step', initialValue: 15, min: 1, max: 30, divisions: 29),
      onChanged: (_) {},
    ),
  );
}

/// A 2 hour maximum shortens the hours wheel to 0, 1 and 2.
@widgetbook.UseCase(name: 'Capped at 2 hours', type: DurationWheelPicker)
Widget durationWheelPickerCapped(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: DurationWheelPicker(maxMinutes: 120, initialMinutes: 90, onChanged: (_) {}),
  );
}
