import 'package:cupertino_ui/cupertino_ui.dart';

import '../typography/typography.dart';

/// Two wheels, hours and minutes, for choosing a length of time. Reports the total in
/// minutes through [onChanged]. The minutes wheel steps by [intervalMinutes] (60 must divide evenly by it), and the hours
/// wheel runs from 0 up to the whole hours of [maxMinutes] (0 to 24 when there is no maximum).
///
/// The wheels do not clamp: a combination above [maxMinutes] can be selected, and the owner shows why it is refused
/// (the picker only reports the number). [initialMinutes] is snapped to the nearest step.
class DurationWheelPicker extends StatefulWidget {
  final int initialMinutes;
  final int intervalMinutes;
  final int? maxMinutes;
  final ValueChanged<int> onChanged;

  const DurationWheelPicker({
    super.key,
    required this.onChanged,
    this.initialMinutes = 0,
    this.intervalMinutes = 15,
    this.maxMinutes,
  });

  /// The minute values on the minutes wheel: 0, the step, twice the step ... below 60.
  static List<int> minuteOptions(int intervalMinutes) => [for (var m = 0; m < 60; m += intervalMinutes) m];

  /// The hour values on the hours wheel.
  static List<int> hourOptions(int? maxMinutes) => [for (var h = 0; h <= (maxMinutes == null ? 24 : maxMinutes ~/ 60); h++) h];

  @override
  State<DurationWheelPicker> createState() => _DurationWheelPickerState();
}

class _DurationWheelPickerState extends State<DurationWheelPicker> {
  static const double _itemExtent = 40;

  late List<int> _hours = DurationWheelPicker.hourOptions(widget.maxMinutes);
  late List<int> _minutes = DurationWheelPicker.minuteOptions(widget.intervalMinutes);
  late int _hourIndex = (widget.initialMinutes ~/ 60).clamp(0, _hours.length - 1);
  late int _minuteIndex = _nearestMinuteIndex(widget.initialMinutes % 60);
  late final FixedExtentScrollController _hourController = FixedExtentScrollController(initialItem: _hourIndex);
  late final FixedExtentScrollController _minuteController = FixedExtentScrollController(initialItem: _minuteIndex);

  int _nearestMinuteIndex(int minutes) {
    var best = 0;
    for (var i = 1; i < _minutes.length; i++) {
      if ((minutes - _minutes[i]).abs() < (minutes - _minutes[best]).abs()) best = i;
    }
    return best;
  }

  void _emit() => widget.onChanged(_hours[_hourIndex] * 60 + _minutes[_minuteIndex]);

  @override
  void didUpdateWidget(DurationWheelPicker old) {
    super.didUpdateWidget(old);
    // A changed maximum or step changes what the wheels offer; keep the chosen values where they still exist.
    if (old.maxMinutes != widget.maxMinutes) {
      _hours = DurationWheelPicker.hourOptions(widget.maxMinutes);
      if (_hourIndex >= _hours.length) {
        _hourIndex = _hours.length - 1;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_hourController.hasClients) _hourController.jumpToItem(_hourIndex);
        });
      }
    }
    if (old.intervalMinutes != widget.intervalMinutes) {
      final current = _minutes[_minuteIndex];
      _minutes = DurationWheelPicker.minuteOptions(widget.intervalMinutes);
      _minuteIndex = _nearestMinuteIndex(current);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_minuteController.hasClients) _minuteController.jumpToItem(_minuteIndex);
      });
    }
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  Widget _wheel({
    required Key key,
    required String headingKey,
    required String unit,
    required List<int> values,
    required FixedExtentScrollController controller,
    required ValueChanged<int> onSelected,
  }) {
    return Expanded(
      child: Column(
        children: [
          LabelMedium(i18nKey: headingKey),
          SizedBox(
            height: _itemExtent * 4,
            child: CupertinoPicker(
              key: key,
              scrollController: controller,
              itemExtent: _itemExtent,
              onSelectedItemChanged: onSelected,
              children: [for (final v in values) Center(child: BodyLarge(rawText: '$v $unit'))],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _wheel(
          key: const ValueKey('duration-wheel-hours'),
          headingKey: 'inputs.durationWheel.hours',
          unit: 'h',
          values: _hours,
          controller: _hourController,
          onSelected: (i) {
            _hourIndex = i;
            _emit();
          },
        ),
        _wheel(
          key: const ValueKey('duration-wheel-minutes'),
          headingKey: 'inputs.durationWheel.minutes',
          unit: 'min',
          values: _minutes,
          controller: _minuteController,
          onSelected: (i) {
            _minuteIndex = i;
            _emit();
          },
        ),
      ],
    );
  }
}
