import 'package:material_ui/material_ui.dart';
import 'package:__SLUG__/components/elements/containers/Avatar.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Name only', type: Avatar)
Widget avatarNameOnly(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: Avatar(name: context.knobs.string(label: 'Name', initialValue: 'Jane Doe')),
  );
}

@widgetbook.UseCase(name: 'With subtitle', type: Avatar)
Widget avatarWithSubtitle(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: Avatar(
      name: context.knobs.string(label: 'Name', initialValue: 'Jane Doe'),
      subtitle: context.knobs.string(label: 'Subtitle', initialValue: 'jane@example.com'),
    ),
  );
}

@widgetbook.UseCase(name: 'With photo and subtitle', type: Avatar)
Widget avatarWithPhotoAndSubtitle(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: Avatar(
      name: context.knobs.string(label: 'Name', initialValue: 'Jane Doe'),
      avatarUrl: context.knobs.string(
        label: 'Avatar URL',
        initialValue: 'https://i.pravatar.cc/150',
      ),
      subtitle: context.knobs.string(label: 'Subtitle', initialValue: 'jane@example.com'),
    ),
  );
}
