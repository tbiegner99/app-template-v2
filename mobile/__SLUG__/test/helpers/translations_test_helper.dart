import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:__SLUG__/components/i18n/Dictionary.dart';
import 'package:__SLUG__/components/i18n/TranslationsProvider.dart';

/// The app's real English dictionary (`assets/i18n/en.json`), so widget tests
/// assert the strings users actually see and fail on a missing key.
final Dictionary englishDictionary = _load();

Dictionary _load([Locale locale = const Locale('en')]) {
  final json = jsonDecode(File('assets/i18n/en.json').readAsStringSync()) as Map<String, dynamic>;
  final entries = (json['dictionary'] as Map<String, dynamic>).map((k, v) => MapEntry(k, v as String));
  return Dictionary(entries: entries, locale: locale);
}

/// Wraps [child] in [Translations] backed by [englishDictionary]. Place it
/// above the `MaterialApp`/router or directly around the widget under test.
Widget withEnglish(Widget child) => Translations(
      dictionary: englishDictionary,
      onLocaleChanged: (_) {},
      child: child,
    );

/// Like [withEnglish], but the app's locale is [locale]: the strings stay English, so a test can read them, while
/// anything that follows the app's language (a new contact's default language) sees [locale].
Widget withEnglishStringsIn(Locale locale, Widget child) => Translations(
      dictionary: _load(locale),
      onLocaleChanged: (_) {},
      child: child,
    );
