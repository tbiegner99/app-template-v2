import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:__SLUG__/dark_theme.dart';
import 'package:__SLUG__/theme.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

import 'main.directories.g.dart';

// A real device *is* the viewport being simulated, so the addon only makes
// sense when the catalog itself is running on a larger desktop/web surface.
bool get _showViewportAddon =>
    kIsWeb || !(Platform.isAndroid || Platform.isIOS);

@widgetbook.App()
void main() {
  runApp(const WidgetbookApp());
}

class WidgetbookApp extends StatelessWidget {
  const WidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook(
      // widgetbook's own Material helpers are built on flutter/material.dart, so
      // the app and theme wrappers are supplied here from material_ui.
      appBuilder: _appBuilder,
      directories: directories,
      addons: [
        ThemeAddon<ThemeData>(
          themeBuilder: _themeBuilder,
          themes: [
            WidgetbookTheme(name: 'Light', data: muiTheme),
            WidgetbookTheme(name: 'Dark', data: muiDarkTheme),
          ],
        ),
        if (_showViewportAddon)
          ViewportAddon([
            IosViewports.iPhone13,
            IosViewports.iPad,
          ]),
      ],
    );
  }
}

Widget _appBuilder(BuildContext context, Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Material(child: child),
  );
}

Widget _themeBuilder(BuildContext context, ThemeData theme, Widget child) {
  return Theme(
    data: theme,
    // ignore: deprecated_member_use
    child: MaterialUiCompatibilityBridge(
      child: ColoredBox(
        color: theme.scaffoldBackgroundColor,
        child: DefaultTextStyle(style: theme.textTheme.bodyMedium!, child: child),
      ),
    ),
  );
}
