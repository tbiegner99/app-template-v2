import 'package:material_ui/material_ui.dart';
import 'package:__SLUG__/components/elements/search_box.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: SearchBox)
Widget searchBoxDefault(BuildContext context) {
  final hint = context.knobs.string(label: 'Hint text', initialValue: 'Search lists');
  return SearchBox(hintText: hint, onChanged: (_) {});
}
