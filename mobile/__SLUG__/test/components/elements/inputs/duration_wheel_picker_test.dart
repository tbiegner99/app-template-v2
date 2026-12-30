import 'package:__SLUG__/components/elements/inputs/duration_wheel_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/translations_test_helper.dart';

void main() {
  test('minute options step by the interval below 60', () {
    expect(DurationWheelPicker.minuteOptions(15), [0, 15, 30, 45]);
    expect(DurationWheelPicker.minuteOptions(30), [0, 30]);
    expect(DurationWheelPicker.minuteOptions(5), [for (var m = 0; m < 60; m += 5) m]);
    expect(DurationWheelPicker.minuteOptions(1).length, 60);
  });

  test('hour options run to the maximum\'s whole hours, or to 24 without one', () {
    expect(DurationWheelPicker.hourOptions(120), [0, 1, 2]);
    expect(DurationWheelPicker.hourOptions(150), [0, 1, 2]);
    expect(DurationWheelPicker.hourOptions(59), [0]);
    expect(DurationWheelPicker.hourOptions(null).last, 24);
  });

  Future<List<int>> pumpAndScroll(WidgetTester tester, {int initial = 0, int interval = 15, int? max, Offset? hoursDrag, Offset? minutesDrag}) async {
    final emitted = <int>[];
    await tester.pumpWidget(withEnglish(MaterialApp(
      home: Scaffold(
        body: DurationWheelPicker(initialMinutes: initial, intervalMinutes: interval, maxMinutes: max, onChanged: emitted.add),
      ),
    )));
    if (hoursDrag != null) await tester.drag(find.byKey(const ValueKey('duration-wheel-hours')), hoursDrag);
    if (minutesDrag != null) await tester.drag(find.byKey(const ValueKey('duration-wheel-minutes')), minutesDrag);
    await tester.pumpAndSettle();
    return emitted;
  }

  testWidgets('opens on 0 h 0 m without reporting a value', (tester) async {
    final emitted = await pumpAndScroll(tester);

    expect(emitted, isEmpty);
    expect(find.text('Hours'), findsOneWidget);
    expect(find.text('Minutes'), findsOneWidget);
  });

  testWidgets('scrolling the minutes wheel reports the total', (tester) async {
    final emitted = await pumpAndScroll(tester, minutesDrag: const Offset(0, -40));

    expect(emitted.last, 15);
  });

  testWidgets('scrolling the hours wheel reports whole hours', (tester) async {
    final emitted = await pumpAndScroll(tester, max: 180, hoursDrag: const Offset(0, -80));

    expect(emitted.last, 120);
  });

  testWidgets('an initial value is snapped to the nearest step', (tester) async {
    // 100 min is 1 h 40 min; the nearest step is 45, so one step back is 30: 1 h 30 min.
    final emitted = await pumpAndScroll(tester, initial: 100, interval: 15, minutesDrag: const Offset(0, 40));

    expect(emitted.last, 90);
  });
}
