import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:__SLUG__/components/elements/containers/AvatarIcon.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('shows initials from the first and last words when no avatarUrl', (tester) async {
    await tester.pumpWidget(wrap(const AvatarIcon(name: 'Jane Doe')));

    expect(find.text('JD'), findsOneWidget);
    expect(find.byType(NetworkImage), findsNothing);
  });

  testWidgets('uses only the middle words\' surrounding first/last for a longer name', (tester) async {
    await tester.pumpWidget(wrap(const AvatarIcon(name: 'Jane Q. Doe')));

    expect(find.text('JD'), findsOneWidget);
  });

  testWidgets('falls back to a single initial for a one-word name', (tester) async {
    await tester.pumpWidget(wrap(const AvatarIcon(name: 'Cher')));

    expect(find.text('C'), findsOneWidget);
  });

  testWidgets('renders a photo instead of initials when avatarUrl is provided', (tester) async {
    await tester.pumpWidget(wrap(const AvatarIcon(
      name: 'Jane Doe',
      avatarUrl: 'https://example.com/avatar.png',
    )));
    // Widget tests have no real network — CircleAvatar attempts to resolve
    // the NetworkImage immediately and the fetch fails with a 400, which
    // the test framework otherwise treats as a test failure. Acknowledge
    // it; wiring the URL through is what's under test here, not that the
    // image actually loads.
    tester.takeException();

    final circleAvatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(circleAvatar.foregroundImage, isA<NetworkImage>());
    expect(find.text('JD'), findsNothing);
  });

  testWidgets('falls back to initials when avatarUrl is an empty string', (tester) async {
    await tester.pumpWidget(wrap(const AvatarIcon(name: 'Jane Doe', avatarUrl: '')));

    expect(find.text('JD'), findsOneWidget);
  });
}
