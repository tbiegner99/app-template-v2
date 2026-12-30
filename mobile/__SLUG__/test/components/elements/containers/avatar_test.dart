import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:__SLUG__/components/elements/containers/Avatar.dart';
import 'package:__SLUG__/components/elements/containers/AvatarIcon.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('shows the name and the AvatarIcon', (tester) async {
    await tester.pumpWidget(wrap(const Avatar(name: 'Jane Doe')));

    expect(find.text('Jane Doe'), findsOneWidget);
    expect(find.byType(AvatarIcon), findsOneWidget);
  });

  testWidgets('shows the subtitle when provided', (tester) async {
    await tester.pumpWidget(wrap(const Avatar(name: 'Jane Doe', subtitle: 'jane@example.com')));

    expect(find.text('jane@example.com'), findsOneWidget);
  });

  testWidgets('omits the subtitle when not provided', (tester) async {
    await tester.pumpWidget(wrap(const Avatar(name: 'Jane Doe')));

    expect(find.text('jane@example.com'), findsNothing);
  });

  testWidgets('passes avatarUrl through to the AvatarIcon', (tester) async {
    await tester.pumpWidget(wrap(const Avatar(
      name: 'Jane Doe',
      avatarUrl: 'https://example.com/avatar.png',
    )));
    // See avatar_icon_test.dart — CircleAvatar attempts a real (failing)
    // network fetch in widget tests; acknowledge it rather than let it
    // fail this test, which is only checking prop wiring.
    tester.takeException();

    final icon = tester.widget<AvatarIcon>(find.byType(AvatarIcon));
    expect(icon.avatarUrl, 'https://example.com/avatar.png');
  });
}
