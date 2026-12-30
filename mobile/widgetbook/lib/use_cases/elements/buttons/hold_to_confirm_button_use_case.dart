import 'package:__SLUG__/components/elements/buttons/hold_to_confirm_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Hold-to-confirm button: press and hold to act; a tap or an early release does nothing.

@widgetbook.UseCase(name: 'Danger (start)', type: HoldToConfirmButton)
Widget holdToConfirmDanger(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(24),
    child: HoldToConfirmButton(
      tone: HoldTone.danger,
      icon: Icons.warning_amber_rounded,
      holdDuration: Duration(milliseconds: context.knobs.int.slider(label: 'Hold (ms)', initialValue: 2000, min: 500, max: 4000)),
      semanticLabel: 'Confirm',
      semanticHint: 'Press and hold to confirm',
      onConfirmed: () {},
      child: Text(context.knobs.string(label: 'Label', initialValue: 'Hold to confirm')),
    ),
  );
}

@widgetbook.UseCase(name: 'Success', type: HoldToConfirmButton)
Widget holdToConfirmSuccess(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(24),
    child: HoldToConfirmButton(
      tone: HoldTone.success,
      icon: Icons.check_circle_outline,
      semanticLabel: 'Done',
      semanticHint: 'Press and hold to mark this done',
      onConfirmed: () {},
      child: const Text('Hold when done'),
    ),
  );
}

@widgetbook.UseCase(name: 'Disabled (no signal)', type: HoldToConfirmButton)
Widget holdToConfirmDisabled(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(24),
    child: HoldToConfirmButton(
      enabled: context.knobs.boolean(label: 'Enabled', initialValue: false),
      disabledMessage: 'No signal. Connect to the internet to continue.',
      semanticLabel: 'Confirm',
      semanticHint: 'Not available without a connection',
      onConfirmed: () {},
      child: const Text('Hold to confirm'),
    ),
  );
}
