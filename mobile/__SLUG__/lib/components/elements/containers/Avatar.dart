import 'package:material_ui/material_ui.dart';

import 'AvatarIcon.dart';
import '../typography/typography.dart';

/// An [AvatarIcon] paired with the user's name (and an optional subtitle,
/// e.g. an email address or role) laid out beside it.
class Avatar extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final String? subtitle;
  final double iconSize;

  const Avatar({
    super.key,
    required this.name,
    this.avatarUrl,
    this.subtitle,
    this.iconSize = 40,
  });

  @override
  Widget build(BuildContext context) {

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AvatarIcon(name: name, avatarUrl: avatarUrl, size: iconSize),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TitleMedium(rawText: name, overflow: TextOverflow.ellipsis),
              if (subtitle != null && subtitle!.isNotEmpty)
                BodySmall(rawText: subtitle!, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }
}
