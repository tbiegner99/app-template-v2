import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:__SLUG__/components/elements/search_box.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('shows the given hint text', (tester) async {
    await tester.pumpWidget(wrap(SearchBox(hintText: 'Search lists', onChanged: (_) {})));

    final field = tester.widget<TextField>(find.byKey(const ValueKey('search-box')));
    expect(field.decoration?.hintText, 'Search lists');
  });

  testWidgets('defaults to "Search" when no hint is given', (tester) async {
    await tester.pumpWidget(wrap(SearchBox(onChanged: (_) {})));

    final field = tester.widget<TextField>(find.byKey(const ValueKey('search-box')));
    expect(field.decoration?.hintText, 'Search');
  });

  testWidgets('invokes onChanged with the typed text', (tester) async {
    String? received;
    await tester.pumpWidget(wrap(SearchBox(onChanged: (v) => received = v)));

    await tester.enterText(find.byKey(const ValueKey('search-box')), 'fam');

    expect(received, 'fam');
  });

  testWidgets('reflects an externally-provided controller', (tester) async {
    final controller = TextEditingController(text: 'preset');
    await tester.pumpWidget(wrap(SearchBox(onChanged: (_) {}, controller: controller)));

    expect(find.text('preset'), findsOneWidget);
  });
}
