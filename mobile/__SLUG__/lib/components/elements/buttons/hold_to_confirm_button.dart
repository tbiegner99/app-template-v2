import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../../../palette.dart';

/// What a hold-to-confirm button asks for, which picks its colour. [danger] is for starting something urgent or
/// destructive; [success] is for confirming or undoing it.
enum HoldTone { danger, success }

/// How long a deliberate hold lasts before it counts (about two seconds). Long enough
/// that a touch in a pocket or a stray tap never reaches it, short enough to be usable in an emergency.
const Duration kDefaultHoldDuration = Duration(milliseconds: 2000);

/// A button that only acts after being pressed and held for [holdDuration]. A tap, or a hold that ends early, does
/// nothing. While held, the button fills from the left so the user can see how much longer to hold; letting go (or
/// anything that cancels the touch, such as a scroll, a phone call or the app going to the background) empties it
/// again and cancels the attempt.
///
/// [onConfirmed] is called once per completed hold. The button then stays full until the finger lifts, so a long
/// continued press cannot confirm twice.
///
/// A hold is not possible for every user, so the button also exposes one custom accessibility action
/// ([accessibleActionLabel]). It calls [onAccessibleConfirm], which the host answers with its own confirmation step
/// (a dialog); the button never confirms on a plain screen-reader tap.
class HoldToConfirmButton extends StatefulWidget {
  /// The label inside the button.
  final Widget child;

  /// Called once when a hold completes.
  final VoidCallback onConfirmed;

  /// How long the press must last.
  final Duration holdDuration;

  /// False greys the button out and ignores presses; [disabledMessage] says why.
  final bool enabled;

  /// Shown under the button while it is disabled (for example "No signal").
  final String? disabledMessage;

  /// Spoken by screen readers instead of the visible label, and the one-line instruction that follows it.
  final String semanticLabel;
  final String semanticHint;

  /// The label of the screen-reader alternative to holding; null leaves it out.
  final String? accessibleActionLabel;

  /// Called when the screen-reader alternative is used. The host must ask the user to confirm before acting.
  final VoidCallback? onAccessibleConfirm;

  final HoldTone tone;
  final IconData? icon;

  const HoldToConfirmButton({
    super.key,
    required this.child,
    required this.onConfirmed,
    required this.semanticLabel,
    required this.semanticHint,
    this.holdDuration = kDefaultHoldDuration,
    this.enabled = true,
    this.disabledMessage,
    this.accessibleActionLabel,
    this.onAccessibleConfirm,
    this.tone = HoldTone.danger,
    this.icon,
  });

  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

class _HoldToConfirmButtonState extends State<HoldToConfirmButton>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _progress;
  // The pointer that started the current hold; any other pointer is ignored so a second finger cannot extend or end it.
  int? _holdingPointer;
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(vsync: this, duration: widget.holdDuration)..addStatusListener(_onStatus);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(HoldToConfirmButton old) {
    super.didUpdateWidget(old);
    if (old.holdDuration != widget.holdDuration) _progress.duration = widget.holdDuration;
    if (old.enabled && !widget.enabled) _cancel();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _progress.dispose();
    super.dispose();
  }

  /// An interruption (a call, the lock screen, the app switcher) cancels a hold in progress (spec edge case).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _cancel();
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _confirmed || !mounted) return;
    _confirmed = true;
    HapticFeedback.heavyImpact();
    widget.onConfirmed();
  }

  void _start(PointerDownEvent e) {
    if (!widget.enabled || _holdingPointer != null) return;
    _holdingPointer = e.pointer;
    _confirmed = false;
    HapticFeedback.selectionClick();
    _progress.forward(from: 0);
  }

  void _end(PointerEvent e) {
    if (e.pointer != _holdingPointer) return;
    _cancel();
  }

  void _cancel() {
    _holdingPointer = null;
    _confirmed = false;
    // Unconditional: a tap that lifts before the first frame has progress 0 but a running ticker, and it must stop.
    _progress.reset();
  }

  Color _fill(ColorScheme scheme) => widget.tone == HoldTone.danger ? scheme.error : SemanticColors.success;

  Color _onFill(ColorScheme scheme) => widget.tone == HoldTone.danger ? scheme.onError : Colors.white;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = widget.enabled;
    final base = enabled ? _fill(scheme).withValues(alpha: 0.55) : scheme.surfaceContainerHighest;
    final fg = enabled ? _onFill(scheme) : scheme.onSurface.withValues(alpha: 0.5);

    final button = Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      hint: widget.semanticHint,
      excludeSemantics: true,
      customSemanticsActions: {
        if (enabled && widget.accessibleActionLabel != null && widget.onAccessibleConfirm != null)
          CustomSemanticsAction(label: widget.accessibleActionLabel!): widget.onAccessibleConfirm!,
      },
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _start,
        onPointerUp: _end,
        onPointerCancel: _end,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(child: ColoredBox(color: base)),
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _progress,
                    builder: (context, _) => Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: _progress.value,
                        heightFactor: 1,
                        child: ColoredBox(color: _fill(scheme)),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 17),
                    textAlign: TextAlign.center,
                    child: IconTheme.merge(
                      data: IconThemeData(color: fg, size: 24),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (widget.icon != null) ...[Icon(widget.icon), const SizedBox(width: 10)],
                          Flexible(child: widget.child),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (enabled || widget.disabledMessage == null) return button;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        button,
        const SizedBox(height: 8),
        Text(
          widget.disabledMessage!,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.error),
        ),
      ],
    );
  }
}
