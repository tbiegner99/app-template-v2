import 'package:material_ui/material_ui.dart';
import 'package:__SLUG__/components/elements/containers/AvatarIcon.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Initials', type: AvatarIcon)
Widget avatarIconInitials(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: AvatarIcon(
      name: context.knobs.string(label: 'Name', initialValue: 'Jane Doe'),
      size: context.knobs.double.slider(label: 'Size', initialValue: 40, min: 16, max: 96),
    ),
  );
}

@widgetbook.UseCase(name: 'Photo', type: AvatarIcon)
Widget avatarIconPhoto(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: AvatarIcon(
      name: context.knobs.string(label: 'Name', initialValue: 'Jane Doe'),
      avatarUrl: context.knobs.string(
        label: 'Avatar URL',
        initialValue: 'https://i.pravatar.cc/150',
      ),
      size: context.knobs.double.slider(label: 'Size', initialValue: 40, min: 16, max: 96),
    ),
  );
}
