import 'package:__SLUG__/components/elements/buttons/hold_to_confirm_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));

HoldToConfirmButton _button({
  required VoidCallback onConfirmed,
  bool enabled = true,
  String? disabledMessage,
  Duration holdDuration = const Duration(seconds: 2),
  String? accessibleActionLabel,
  VoidCallback? onAccessibleConfirm,
  HoldTone tone = HoldTone.danger,
}) =>
    HoldToConfirmButton(
      onConfirmed: onConfirmed,
      enabled: enabled,
      disabledMessage: disabledMessage,
      holdDuration: holdDuration,
      accessibleActionLabel: accessibleActionLabel,
      onAccessibleConfirm: onAccessibleConfirm,
      tone: tone,
      semanticLabel: 'Panic',
      semanticHint: 'Press and hold for two seconds',
      child: const Text('Hold for panic'),
    );

/// Presses the button and pumps the frame that starts the hold: an animation's clock starts on its first frame, so
/// the hold is measured from there, as it is on a device.
Future<TestGesture> _press(WidgetTester tester, {int? pointer}) async {
  final gesture = await tester.startGesture(tester.getCenter(find.byType(HoldToConfirmButton)), pointer: pointer);
  await tester.pump();
  return gesture;
}

void main() {
  testWidgets('a full hold confirms exactly once', (tester) async {
    var confirmed = 0;
    await tester.pumpWidget(_host(_button(onConfirmed: () => confirmed++)));

    final gesture = await _press(tester);
    await tester.pump(const Duration(milliseconds: 1900));
    expect(confirmed, 0, reason: 'not before the hold has lasted its full duration');
    await tester.pump(const Duration(milliseconds: 200));
    expect(confirmed, 1);

    await tester.pump(const Duration(seconds: 3));
    expect(confirmed, 1, reason: 'a hold that goes on must not confirm again');
    await gesture.up();
    await tester.pump();
    expect(confirmed, 1);
  });

  testWidgets('a tap does nothing', (tester) async {
    var confirmed = 0;
    await tester.pumpWidget(_host(_button(onConfirmed: () => confirmed++)));

    await tester.tap(find.byType(HoldToConfirmButton));
    await tester.pumpAndSettle();

    expect(confirmed, 0);
  });

  testWidgets('releasing early cancels, and the next hold starts from zero', (tester) async {
    var confirmed = 0;
    await tester.pumpWidget(_host(_button(onConfirmed: () => confirmed++)));

    final first = await _press(tester);
    await tester.pump(const Duration(milliseconds: 1500));
    await first.up();
    await tester.pump();
    expect(confirmed, 0);

    final second = await _press(tester);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(confirmed, 0, reason: 'the earlier 1.5 s must not count towards this hold');
    await tester.pump(const Duration(milliseconds: 600));
    expect(confirmed, 1);
    await second.up();
  });

  testWidgets('a cancelled touch (a scroll, an interruption) cancels the hold', (tester) async {
    var confirmed = 0;
    await tester.pumpWidget(_host(_button(onConfirmed: () => confirmed++)));

    final gesture = await _press(tester);
    await tester.pump(const Duration(milliseconds: 1500));
    await gesture.cancel();
    await tester.pump(const Duration(seconds: 3));

    expect(confirmed, 0);
  });

  testWidgets('the app going to the background cancels a hold in progress', (tester) async {
    var confirmed = 0;
    await tester.pumpWidget(_host(_button(onConfirmed: () => confirmed++)));

    await _press(tester);
    await tester.pump(const Duration(milliseconds: 1500));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump(const Duration(seconds: 3));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    expect(confirmed, 0);
  });

  testWidgets('a second finger does not extend or end the hold', (tester) async {
    var confirmed = 0;
    await tester.pumpWidget(_host(_button(onConfirmed: () => confirmed++)));
    final center = tester.getCenter(find.byType(HoldToConfirmButton));

    final first = await _press(tester, pointer: 1);
    await tester.pump(const Duration(milliseconds: 1000));
    final second = await tester.startGesture(center, pointer: 2);
    await second.up();
    await tester.pump(const Duration(milliseconds: 500));
    expect(confirmed, 0, reason: 'lifting the second finger leaves the first hold running');
    await tester.pump(const Duration(milliseconds: 600));
    expect(confirmed, 1);
    await first.up();
  });

  testWidgets('a disabled button ignores a full hold and says why', (tester) async {
    var confirmed = 0;
    await tester.pumpWidget(_host(_button(onConfirmed: () => confirmed++, enabled: false, disabledMessage: 'No signal')));

    final gesture = await _press(tester);
    await tester.pump(const Duration(seconds: 3));
    await gesture.up();

    expect(confirmed, 0);
    expect(find.text('No signal'), findsOneWidget);
  });

  testWidgets('becoming disabled mid-hold cancels it', (tester) async {
    var confirmed = 0;
    final enabled = ValueNotifier(true);
    await tester.pumpWidget(_host(ValueListenableBuilder<bool>(
      valueListenable: enabled,
      builder: (_, on, __) => _button(onConfirmed: () => confirmed++, enabled: on),
    )));

    await _press(tester);
    await tester.pump(const Duration(milliseconds: 1500));
    enabled.value = false;
    await tester.pump(const Duration(milliseconds: 16)); // the frame that applies the change, as on a device
    await tester.pump(const Duration(seconds: 3));

    expect(confirmed, 0);
  });

  testWidgets('a custom hold duration is honoured', (tester) async {
    var confirmed = 0;
    await tester.pumpWidget(_host(_button(onConfirmed: () => confirmed++, holdDuration: const Duration(milliseconds: 500))));

    await _press(tester);
    await tester.pump(const Duration(milliseconds: 600));

    expect(confirmed, 1);
  });

  testWidgets('screen readers get a label, a hint and no plain tap action', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(_button(onConfirmed: () {})));

    final data = tester.getSemantics(find.byType(HoldToConfirmButton)).getSemanticsData();
    expect(data.label, 'Panic');
    expect(data.hint, 'Press and hold for two seconds');
    expect(data.hasAction(SemanticsAction.tap), isFalse, reason: 'a screen-reader tap must never confirm');
    handle.dispose();
  });

  testWidgets('the accessible alternative is offered only when enabled, and calls the host', (tester) async {
    final handle = tester.ensureSemantics();
    var asked = 0;
    await tester.pumpWidget(_host(_button(
      onConfirmed: () {},
      accessibleActionLabel: 'Start panic',
      onAccessibleConfirm: () => asked++,
    )));

    final node = tester.getSemantics(find.byType(HoldToConfirmButton));
    final ids = node.getSemanticsData().customSemanticsActionIds;
    expect(ids, hasLength(1));

    final action = CustomSemanticsAction.getAction(ids!.first)!;
    expect(action.label, 'Start panic');
    tester.binding.pipelineOwner.semanticsOwner!.performAction(node.id, SemanticsAction.customAction, ids.first);
    expect(asked, 1);

    await tester.pumpWidget(_host(_button(
      onConfirmed: () {},
      enabled: false,
      accessibleActionLabel: 'Start panic',
      onAccessibleConfirm: () => asked++,
    )));
    final disabledNode = tester.getSemantics(find.byType(HoldToConfirmButton));
    expect(disabledNode.getSemanticsData().customSemanticsActionIds ?? <int>[], isEmpty);
    handle.dispose();
  });

  testWidgets('both tones render a label', (tester) async {
    for (final tone in HoldTone.values) {
      await tester.pumpWidget(_host(_button(onConfirmed: () {}, tone: tone)));
      expect(find.text('Hold for panic'), findsOneWidget, reason: tone.name);
    }
  });
}
