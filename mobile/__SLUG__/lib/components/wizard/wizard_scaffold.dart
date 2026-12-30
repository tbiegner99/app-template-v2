import 'package:material_ui/material_ui.dart';
import '../elements/buttons/buttons.dart';
import '../elements/typography/typography.dart';

/// One step of a [WizardScaffold] flow. [builder] renders the step's
/// content; [isValid] gates the Continue/Save action — [state] is whatever
/// opaque state object the caller's flow keeps (research.md #7). Generic —
/// knows nothing about action plans or any other specific flow.
class WizardStep<T> {
  final String key;
  final String label;
  final WidgetBuilder builder;
  final bool Function(T state) isValid;

  const WizardStep({
    required this.key,
    required this.label,
    required this.builder,
    required this.isValid,
  });
}

/// A generic, reusable multi-step wizard shell: step indicator, per-step
/// content (from each [WizardStep.builder]), and Back/Continue/Save
/// navigation gated by [WizardStep.isValid]. Step config is data, not
/// hard-coded flow logic — a future multi-step flow can reuse this
/// unmodified (Constitution Principle I, research.md #7).
///
/// The wizard's steps are transient, unsaved editing state — not
/// individually deep-linkable routes (Constitution Principle IX).
class WizardScaffold<T> extends StatefulWidget {
  final List<WizardStep<T>> steps;
  final T state;
  final String title;
  final String saveLabel;
  final String continueLabel;
  final String cancelTooltip;
  final Future<void> Function() onSave;
  final VoidCallback? onCancel;

  /// [saveLabel]/[continueLabel]/[cancelTooltip] default to English literals
  /// only because this component doesn't know about any dictionary of its
  /// own (it's generic — research.md #7); callers in an internationalized
  /// app should always pass their own translated strings.
  const WizardScaffold({
    super.key,
    required this.steps,
    required this.state,
    required this.title,
    this.saveLabel = 'Save',
    this.continueLabel = 'Continue',
    this.cancelTooltip = 'Cancel',
    required this.onSave,
    this.onCancel,
  });

  @override
  State<WizardScaffold<T>> createState() => _WizardScaffoldState<T>();
}

class _WizardScaffoldState<T> extends State<WizardScaffold<T>> {
  int _index = 0;
  bool _saving = false;

  WizardStep<T> get _current => widget.steps[_index];
  bool get _isLastStep => _index == widget.steps.length - 1;
  bool get _canAdvance => _current.isValid(widget.state);

  void _back() {
    if (_index == 0) {
      widget.onCancel?.call();
      return;
    }
    setState(() => _index -= 1);
  }

  void _goTo(int index) {
    if (index > _index && !_priorStepsValid(index)) return;
    setState(() => _index = index);
  }

  /// Whether every step strictly before [index] is currently valid — a
  /// forward jump (via step-icon tap) is only allowed when it wouldn't
  /// skip past an invalid earlier step.
  bool _priorStepsValid(int index) {
    for (var i = 0; i < index; i++) {
      if (!widget.steps[i].isValid(widget.state)) return false;
    }
    return true;
  }

  Future<void> _continueOrSave() async {
    if (!_canAdvance) return;
    if (!_isLastStep) {
      setState(() => _index += 1);
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.onSave();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TitleLarge(rawText: widget.title),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _back),
        actions: [
          if (widget.onCancel != null)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: widget.cancelTooltip,
              onPressed: widget.onCancel,
            ),
        ],
      ),
      body: Column(
        children: [
          _StepIndicator(steps: widget.steps, currentIndex: _index, onStepTap: _goTo),
          Expanded(child: _current.builder(context)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: _isLastStep
                ? PrimaryButton(
                    enabled: _canAdvance && !_saving,
                    onPressed: _continueOrSave,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : LabelLarge(rawText: widget.saveLabel),
                  )
                : PrimaryButton(
                    variant: ButtonVariant.tonal,
                    enabled: _canAdvance,
                    onPressed: _continueOrSave,
                    child: LabelLarge(rawText: widget.continueLabel),
                  ),
          ),
        ),
      ),
    );
  }
}

class _StepIndicator<T> extends StatelessWidget {
  final List<WizardStep<T>> steps;
  final int currentIndex;
  final ValueChanged<int> onStepTap;

  static const _dotDiameter = 20.0;

  const _StepIndicator({required this.steps, required this.currentIndex, required this.onStepTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0)
              Expanded(
                child: SizedBox(height: _dotDiameter, child: Center(child: Divider())),
              ),
            _StepDot(
              label: steps[i].label,
              active: i == currentIndex,
              done: i < currentIndex,
              onTap: () => onStepTap(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  final String label;
  final bool active;
  final bool done;
  final VoidCallback onTap;

  const _StepDot({required this.label, required this.active, required this.done, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = done
        ? theme.colorScheme.primary
        : active
            ? theme.colorScheme.secondary
            : theme.disabledColor;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      // The dot is a fixed width and the label is centered under it, free to be wider: with five steps the
      // labels would otherwise outgrow a phone's width and overflow the row.
      child: SizedBox(
        width: _StepIndicator._dotDiameter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 10,
              backgroundColor: color,
              child: done ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(18),
              child: OverflowBox(
                maxWidth: 80,
                child: LabelSmall(rawText: label, color: color, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
