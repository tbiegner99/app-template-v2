import 'package:material_ui/material_ui.dart';
import 'package:__SLUG__/components/elements/typography/FormattedDate.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: FormattedDate)
Widget formattedDateDefault(BuildContext context) {
  return Center(child: FormattedDate(dateTime: DateTime.now()));
}

@widgetbook.UseCase(name: 'Custom pattern', type: FormattedDate)
Widget formattedDateCustomPattern(BuildContext context) {
  return Center(child: FormattedDate(dateTime: DateTime.now(), pattern: 'EEEE, MMM d'));
}
