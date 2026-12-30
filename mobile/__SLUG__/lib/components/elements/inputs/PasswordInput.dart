import 'package:material_ui/material_ui.dart';
import 'TextInput.dart';

/// A [TextInput] wrapper for password entry: obscures text by default and
/// adds a visibility-toggle suffix icon.
class PasswordInput extends StatefulWidget {
  final String? value;
  final String? labelText;
  final ValueChanged<String>? onChange;
  final FormFieldValidator<String>? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  const PasswordInput({
    super.key,
    this.value,
    this.labelText,
    this.onChange,
    this.validator,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  @override
  State<PasswordInput> createState() => _PasswordInputState();
}

class _PasswordInputState extends State<PasswordInput> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextInput(
      value: widget.value,
      labelText: widget.labelText,
      obscureText: _obscure,
      onChange: widget.onChange,
      validator: widget.validator,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      suffixIcon: IconButton(
        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
  }
}
