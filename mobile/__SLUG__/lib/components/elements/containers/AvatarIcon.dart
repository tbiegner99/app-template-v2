import 'package:material_ui/material_ui.dart';

/// A circular user avatar. Shows the photo at [avatarUrl] when present;
/// otherwise falls back to the user's initials derived from [name] (the
/// first letter of the first word and the first letter of the last word —
/// e.g. "Jane Q. Doe" -> "JD", "Cher" -> "C").
class AvatarIcon extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final double size;

  const AvatarIcon({
    super.key,
    required this.name,
    this.avatarUrl,
    this.size = 40,
  });

  String get _initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '';
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return (words.first.substring(0, 1) + words.last.substring(0, 1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasPhoto = avatarUrl != null && avatarUrl!.isNotEmpty;

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: colorScheme.primaryContainer,
      foregroundImage: hasPhoto ? NetworkImage(avatarUrl!) : null,
      child: hasPhoto
          ? null
          : Text(
              _initials,
              style: TextStyle(
                color: colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
                fontSize: size * 0.4,
              ),
            ),
    );
  }
}
