import 'package:material_ui/material_ui.dart';

import '../../../palette.dart';

enum ButtonSize { small, medium, large }

/// [tonal] is a softer, container-colored style for lower-emphasis actions;
/// [outlined] is a bordered, transparent style for medium-emphasis actions.
enum ButtonVariant { filled, tonal, outlined }

typedef ButtonChild = Widget;

abstract class BaseButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final ButtonChild child;
  final ButtonSize size;
  final ButtonVariant variant;
  final IconData? icon;

  /// Custom leading widget (e.g. a progress spinner); takes precedence over [icon].
  final Widget? leading;
  final bool enabled;

  const BaseButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.size = ButtonSize.medium,
    this.variant = ButtonVariant.filled,
    this.icon,
    this.leading,
    this.enabled = true,
  });

  bool get isTonal => variant == ButtonVariant.tonal;

  bool get isOutlined => variant == ButtonVariant.outlined;

  Color resolveColor(BuildContext context);

  Color resolveTextColor(BuildContext context);

  /// Border and label color when [variant] is [ButtonVariant.outlined].
  Color resolveOutlineColor(BuildContext context) => resolveColor(context);

  double get _verticalPadding {
    switch (size) {
      case ButtonSize.small:
        return 8;
      case ButtonSize.medium:
        return 12;
      case ButtonSize.large:
        return 16;
    }
  }

  double get _horizontalPadding {
    switch (size) {
      case ButtonSize.small:
        return 16;
      case ButtonSize.medium:
        return 20;
      case ButtonSize.large:
        return 28;
    }
  }

  double get _fontSize {
    switch (size) {
      case ButtonSize.small:
        return 13;
      case ButtonSize.medium:
        return 15;
      case ButtonSize.large:
        return 17;
    }
  }

  double get _iconSize {
    switch (size) {
      case ButtonSize.small:
        return 16;
      case ButtonSize.medium:
        return 20;
      case ButtonSize.large:
        return 24;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color bgColor = resolveColor(context);
    final Color fgColor = isOutlined ? resolveOutlineColor(context) : resolveTextColor(context);
    final Widget content = DefaultTextStyle(
      style: TextStyle(fontSize: _fontSize, color: fgColor),
      child: child,
    );
    final padding = EdgeInsets.symmetric(vertical: _verticalPadding, horizontal: _horizontalPadding);
    final textStyle = TextStyle(fontSize: _fontSize, color: fgColor);
    final VoidCallback? onTap = enabled ? onPressed : null;
    final Widget label = icon == null && leading == null
        ? content
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              leading ?? Icon(icon, size: _iconSize, color: fgColor),
              SizedBox(width: 8),
              // Flexible so a long label wraps instead of overflowing a narrow screen.
              Flexible(child: content),
            ],
          );
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: isOutlined
          ? OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: fgColor,
                side: BorderSide(color: fgColor),
                padding: padding,
                textStyle: textStyle,
              ),
              child: label,
            )
          : ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: bgColor,
                foregroundColor: fgColor,
                padding: padding,
                textStyle: textStyle,
              ),
              child: label,
            ),
    );
  }
}

class PrimaryButton extends BaseButton {
  const PrimaryButton({
    super.key,
    required super.onPressed,
    required super.child,
    super.size,
    super.variant,
    super.icon,
    super.leading,
    super.enabled,
  });

  @override
  Color resolveColor(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return isTonal ? scheme.primaryContainer : scheme.primary;
  }

  @override
  Color resolveTextColor(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return isTonal ? scheme.onPrimaryContainer : scheme.onPrimary;
  }

  @override
  Color resolveOutlineColor(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // The dark primary is a pale lavender that reads as washed out on a navy surface; outlined is plain white.
    return scheme.brightness == Brightness.dark ? Colors.white : scheme.primary;
  }
}

class SecondaryButton extends BaseButton {
  const SecondaryButton({
    super.key,
    required super.onPressed,
    required super.child,
    super.size,
    super.variant,
    super.icon,
    super.leading,
    super.enabled,
  });

  @override
  Color resolveColor(BuildContext context) =>
      isTonal ? Theme.of(context).colorScheme.secondaryContainer : SemanticColors.secondary;

  @override
  Color resolveTextColor(BuildContext context) =>
      isTonal ? Theme.of(context).colorScheme.onSecondaryContainer : SemanticColors.primary;

  @override
  Color resolveOutlineColor(BuildContext context) => SemanticColors.primary;
}

class DestructiveButton extends BaseButton {
  const DestructiveButton({
    super.key,
    required super.onPressed,
    required super.child,
    super.size,
    super.variant,
    super.icon,
    super.leading,
    super.enabled,
  });

  @override
  Color resolveColor(BuildContext context) => Theme.of(context).colorScheme.error;

  @override
  Color resolveTextColor(BuildContext context) => Theme.of(context).colorScheme.onError;
}

class WarningButton extends BaseButton {
  const WarningButton({
    super.key,
    required super.onPressed,
    required super.child,
    super.size,
    super.variant,
    super.icon,
    super.leading,
    super.enabled,
  });

  @override
  Color resolveColor(BuildContext context) => SemanticColors.warning;

  @override
  Color resolveTextColor(BuildContext context) => Colors.white;
}

class SuccessButton extends BaseButton {
  const SuccessButton({
    super.key,
    required super.onPressed,
    required super.child,
    super.size,
    super.variant,
    super.icon,
    super.leading,
    super.enabled,
  });

  @override
  Color resolveColor(BuildContext context) => SemanticColors.success;

  @override
  Color resolveTextColor(BuildContext context) => Colors.white;
}

class InfoButton extends BaseButton {
  const InfoButton({
    super.key,
    required super.onPressed,
    required super.child,
    super.size,
    super.variant,
    super.icon,
    super.leading,
    super.enabled,
  });

  @override
  Color resolveColor(BuildContext context) => SemanticColors.info;

  @override
  Color resolveTextColor(BuildContext context) => Colors.white;
}

/// Low-emphasis button (dialog actions, inline links). Wraps [TextButton];
/// pass a typography element as [child] so the label style comes from the theme.
class LinkButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final IconData? icon;
  final bool enabled;

  /// Overrides the foreground (and, for outlined, border) color, e.g. the error color.
  final Color? color;

  const LinkButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.enabled = true,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final onTap = enabled ? onPressed : null;
    final style = color == null ? null : TextButton.styleFrom(foregroundColor: color);
    return icon == null
        ? TextButton(onPressed: onTap, style: style, child: child)
        : TextButton.icon(onPressed: onTap, style: style, icon: Icon(icon), label: child);
  }
}
