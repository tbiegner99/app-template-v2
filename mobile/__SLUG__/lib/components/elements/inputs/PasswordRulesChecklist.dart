import 'package:material_ui/material_ui.dart';
import '../typography/typography.dart';
import 'package:__SLUG__/components/i18n/TranslationsProvider.dart';

/// A single password strength rule: a translation key for its label and a
/// predicate that tests whether a candidate password satisfies it.
class PasswordRule {
  final String labelKey;
  final bool Function(String password) test;

  const PasswordRule({required this.labelKey, required this.test});
}

/// Password rules enforced by the backend (see `validatePassword` in the
/// Go backend's `main.go`) — kept in sync so client-side feedback matches
/// what the server will actually accept.
final List<PasswordRule> passwordRules = [
  PasswordRule(labelKey: 'auth.signup.passwordRule.length', test: (p) => p.length >= 8),
  PasswordRule(labelKey: 'auth.signup.passwordRule.uppercase', test: (p) => RegExp(r'[A-Z]').hasMatch(p)),
  PasswordRule(labelKey: 'auth.signup.passwordRule.lowercase', test: (p) => RegExp(r'[a-z]').hasMatch(p)),
  PasswordRule(labelKey: 'auth.signup.passwordRule.digit', test: (p) => RegExp(r'[0-9]').hasMatch(p)),
  PasswordRule(labelKey: 'auth.signup.passwordRule.symbol', test: (p) => RegExp(r'[^A-Za-z0-9]').hasMatch(p)),
];

bool passwordMeetsAllRules(String password) => passwordRules.every((rule) => rule.test(password));

/// Live checklist showing which [passwordRules] the given [password]
/// currently satisfies.
class PasswordRulesChecklist extends StatelessWidget {
  final String password;

  const PasswordRulesChecklist({super.key, required this.password});

  @override
  Widget build(BuildContext context) {
    final dict = Translations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final rule in passwordRules)
          _RuleRow(met: rule.test(password), label: dict.translate(rule.labelKey, null)),
      ],
    );
  }
}

class _RuleRow extends StatelessWidget {
  final bool met;
  final String label;

  const _RuleRow({required this.met, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = met ? Colors.green : Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(met ? Icons.check_circle : Icons.cancel_outlined, size: 16, color: color),
          const SizedBox(width: 6),
          BodySmall(rawText: label, color: color),
        ],
      ),
    );
  }
}
