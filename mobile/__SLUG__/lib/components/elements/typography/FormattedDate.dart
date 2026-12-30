import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

/// Formats [dateTime] for display, rendered in the device's current
/// timezone ([tz.local]) unless [timeZone] is explicitly passed — reusable
/// wherever a human-readable date/time is shown, in place of an ad hoc
/// `DateFormat` declared per screen (Principle I).
///
/// [tz.local] is set once, at app startup, by
/// `NotificationService.init()`/`LocalNotifications.init()` (already
/// required for scheduled notifications — see `local_notifications.dart`).
/// If that hasn't run yet (e.g. a widget test that renders this component
/// in isolation), [format] falls back to formatting [dateTime] as-is,
/// un-converted, rather than throwing.
class FormattedDate extends StatelessWidget {
  final DateTime dateTime;

  /// An [intl] `DateFormat` pattern. Defaults to `MMM d, yyyy hh:mm a`
  /// (e.g. "Sep 24, 2026 08:15 AM").
  final String pattern;

  /// Renders in this timezone instead of the device's current one
  /// ([tz.local]) when set.
  final tz.Location? timeZone;

  final TextStyle? style;

  const FormattedDate({
    super.key,
    required this.dateTime,
    this.pattern = 'MMM d, yyyy hh:mm a',
    this.timeZone,
    this.style,
  });

  /// The formatting logic behind [FormattedDate], exposed standalone for
  /// call sites that need the string itself (e.g. interpolated into a
  /// larger sentence) rather than a standalone [Text] widget.
  static String format(DateTime dateTime, {String pattern = 'MMM d, yyyy hh:mm a', tz.Location? timeZone}) {
    try {
      final zoned = tz.TZDateTime.from(dateTime, timeZone ?? tz.local);
      return DateFormat(pattern).format(zoned);
    } catch (_) {
      // tz.local not yet set (LocalNotifications.init() hasn't run) —
      // format the DateTime un-converted rather than throw.
      return DateFormat(pattern).format(dateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(format(dateTime, pattern: pattern, timeZone: timeZone), style: style);
  }
}
