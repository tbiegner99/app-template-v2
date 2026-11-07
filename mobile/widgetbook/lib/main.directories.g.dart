// dart format width=80
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering

// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AppGenerator
// **************************************************************************

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:widgetbook/widgetbook.dart' as _widgetbook;
import 'package:widgetbook_catalog/use_cases/elements/buttons/buttons_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_buttons_buttons_use_case;
import 'package:widgetbook_catalog/use_cases/elements/buttons/hold_to_confirm_button_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_buttons_hold_to_confirm_button_use_case;
import 'package:widgetbook_catalog/use_cases/elements/containers/app_map_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_containers_app_map_use_case;
import 'package:widgetbook_catalog/use_cases/elements/containers/avatar_icon_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_containers_avatar_icon_use_case;
import 'package:widgetbook_catalog/use_cases/elements/containers/avatar_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_containers_avatar_use_case;
import 'package:widgetbook_catalog/use_cases/elements/containers/card_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_containers_card_use_case;
import 'package:widgetbook_catalog/use_cases/elements/containers/editable_app_map_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_containers_editable_app_map_use_case;
import 'package:widgetbook_catalog/use_cases/elements/inputs/date_range_selector_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_inputs_date_range_selector_use_case;
import 'package:widgetbook_catalog/use_cases/elements/inputs/date_selector_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_inputs_date_selector_use_case;
import 'package:widgetbook_catalog/use_cases/elements/inputs/duration_wheel_picker_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_inputs_duration_wheel_picker_use_case;
import 'package:widgetbook_catalog/use_cases/elements/inputs/password_input_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_inputs_password_input_use_case;
import 'package:widgetbook_catalog/use_cases/elements/inputs/password_rules_checklist_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_inputs_password_rules_checklist_use_case;
import 'package:widgetbook_catalog/use_cases/elements/inputs/phone_input_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_inputs_phone_input_use_case;
import 'package:widgetbook_catalog/use_cases/elements/inputs/signature_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_inputs_signature_use_case;
import 'package:widgetbook_catalog/use_cases/elements/inputs/text_input_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_inputs_text_input_use_case;
import 'package:widgetbook_catalog/use_cases/elements/navigation/bottom_nav_bar_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_navigation_bottom_nav_bar_use_case;
import 'package:widgetbook_catalog/use_cases/elements/search_box_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_search_box_use_case;
import 'package:widgetbook_catalog/use_cases/elements/typography/formatted_date_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_typography_formatted_date_use_case;
import 'package:widgetbook_catalog/use_cases/elements/typography/typography_use_case.dart'
    as _widgetbook_catalog_use_cases_elements_typography_typography_use_case;
import 'package:widgetbook_catalog/use_cases/style_guide/colors_use_case.dart'
    as _widgetbook_catalog_use_cases_style_guide_colors_use_case;
import 'package:widgetbook_catalog/use_cases/style_guide/theme_tokens_use_case.dart'
    as _widgetbook_catalog_use_cases_style_guide_theme_tokens_use_case;
import 'package:widgetbook_catalog/use_cases/style_guide/typography_scale_use_case.dart'
    as _widgetbook_catalog_use_cases_style_guide_typography_scale_use_case;
import 'package:widgetbook_catalog/use_cases/wizard/wizard_scaffold_use_case.dart'
    as _widgetbook_catalog_use_cases_wizard_wizard_scaffold_use_case;

final directories = <_widgetbook.WidgetbookNode>[
  _widgetbook.WidgetbookComponent(
    name: 'AppElevation',
    useCases: [
      _widgetbook.WidgetbookUseCase(
        name: 'Elevation',
        builder: _widgetbook_catalog_use_cases_style_guide_theme_tokens_use_case
            .themeTokensUseCase,
      ),
    ],
  ),
  _widgetbook.WidgetbookComponent(
    name: 'AppPalette',
    useCases: [
      _widgetbook.WidgetbookUseCase(
        name: 'Palette',
        builder: _widgetbook_catalog_use_cases_style_guide_colors_use_case
            .colorsUseCase,
      ),
    ],
  ),
  _widgetbook.WidgetbookFolder(
    name: 'components',
    children: [
      _widgetbook.WidgetbookFolder(
        name: 'elements',
        children: [
          _widgetbook.WidgetbookComponent(
            name: 'SearchBox',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'Default',
                builder:
                    _widgetbook_catalog_use_cases_elements_search_box_use_case
                        .searchBoxDefault,
              ),
            ],
          ),
          _widgetbook.WidgetbookFolder(
            name: 'buttons',
            children: [
              _widgetbook.WidgetbookComponent(
                name: 'DestructiveButton',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Default',
                    builder:
                        _widgetbook_catalog_use_cases_elements_buttons_buttons_use_case
                            .destructiveButtonDefault,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'HoldToConfirmButton',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Danger (start)',
                    builder:
                        _widgetbook_catalog_use_cases_elements_buttons_hold_to_confirm_button_use_case
                            .holdToConfirmDanger,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Disabled (no signal)',
                    builder:
                        _widgetbook_catalog_use_cases_elements_buttons_hold_to_confirm_button_use_case
                            .holdToConfirmDisabled,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Success',
                    builder:
                        _widgetbook_catalog_use_cases_elements_buttons_hold_to_confirm_button_use_case
                            .holdToConfirmSuccess,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'PrimaryButton',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Default',
                    builder:
                        _widgetbook_catalog_use_cases_elements_buttons_buttons_use_case
                            .primaryButtonDefault,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Disabled',
                    builder:
                        _widgetbook_catalog_use_cases_elements_buttons_buttons_use_case
                            .primaryButtonDisabled,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'With icon',
                    builder:
                        _widgetbook_catalog_use_cases_elements_buttons_buttons_use_case
                            .primaryButtonWithIcon,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'SecondaryButton',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Default',
                    builder:
                        _widgetbook_catalog_use_cases_elements_buttons_buttons_use_case
                            .secondaryButtonDefault,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'WarningButton',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Default',
                    builder:
                        _widgetbook_catalog_use_cases_elements_buttons_buttons_use_case
                            .warningButtonDefault,
                  ),
                ],
              ),
            ],
          ),
          _widgetbook.WidgetbookFolder(
            name: 'containers',
            children: [
              _widgetbook.WidgetbookComponent(
                name: 'AppMap',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Empty',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_app_map_use_case
                            .mapEmpty,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Fixed height',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_app_map_use_case
                            .mapFixedHeight,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Markers, paths, and polygons',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_app_map_use_case
                            .mapCombined,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'With circles',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_app_map_use_case
                            .mapWithCircles,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'With markers',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_app_map_use_case
                            .mapWithMarkers,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'With paths',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_app_map_use_case
                            .mapWithPaths,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'With polygons',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_app_map_use_case
                            .mapWithPolygons,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'Avatar',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Name only',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_avatar_use_case
                            .avatarNameOnly,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'With photo and subtitle',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_avatar_use_case
                            .avatarWithPhotoAndSubtitle,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'With subtitle',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_avatar_use_case
                            .avatarWithSubtitle,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'AvatarIcon',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Initials',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_avatar_icon_use_case
                            .avatarIconInitials,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Photo',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_avatar_icon_use_case
                            .avatarIconPhoto,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'CustomCard',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Long content',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_card_use_case
                            .cardLongContent,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Short content',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_card_use_case
                            .cardShortContent,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'EditableAppMap',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Empty',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_editable_app_map_use_case
                            .editableMapEmpty,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Markers only',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_editable_app_map_use_case
                            .editableMapMarkersOnly,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'With initial shapes',
                    builder:
                        _widgetbook_catalog_use_cases_elements_containers_editable_app_map_use_case
                            .editableMapWithInitialShapes,
                  ),
                ],
              ),
            ],
          ),
          _widgetbook.WidgetbookFolder(
            name: 'inputs',
            children: [
              _widgetbook.WidgetbookComponent(
                name: 'DateRangeSelector',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Default',
                    builder:
                        _widgetbook_catalog_use_cases_elements_inputs_date_range_selector_use_case
                            .dateRangeSelectorDefault,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'DateSelector',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Date and time',
                    builder:
                        _widgetbook_catalog_use_cases_elements_inputs_date_selector_use_case
                            .dateSelectorWithTime,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Date only',
                    builder:
                        _widgetbook_catalog_use_cases_elements_inputs_date_selector_use_case
                            .dateSelectorDateOnly,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'DurationWheelPicker',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Capped at 2 hours',
                    builder:
                        _widgetbook_catalog_use_cases_elements_inputs_duration_wheel_picker_use_case
                            .durationWheelPickerCapped,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Default',
                    builder:
                        _widgetbook_catalog_use_cases_elements_inputs_duration_wheel_picker_use_case
                            .durationWheelPickerDefault,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'PasswordInput',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Default',
                    builder:
                        _widgetbook_catalog_use_cases_elements_inputs_password_input_use_case
                            .passwordInputDefault,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Error state',
                    builder:
                        _widgetbook_catalog_use_cases_elements_inputs_password_input_use_case
                            .passwordInputError,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'PasswordRulesChecklist',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Default',
                    builder:
                        _widgetbook_catalog_use_cases_elements_inputs_password_rules_checklist_use_case
                            .passwordRulesChecklistDefault,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'PhoneInput',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Default',
                    builder:
                        _widgetbook_catalog_use_cases_elements_inputs_phone_input_use_case
                            .phoneInputDefault,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'SignatureInput',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Default',
                    builder:
                        _widgetbook_catalog_use_cases_elements_inputs_signature_use_case
                            .signatureInputDefault,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'TextInput',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Default',
                    builder:
                        _widgetbook_catalog_use_cases_elements_inputs_text_input_use_case
                            .textInputDefault,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Error state',
                    builder:
                        _widgetbook_catalog_use_cases_elements_inputs_text_input_use_case
                            .textInputError,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Obscured (password)',
                    builder:
                        _widgetbook_catalog_use_cases_elements_inputs_text_input_use_case
                            .textInputObscured,
                  ),
                ],
              ),
            ],
          ),
          _widgetbook.WidgetbookFolder(
            name: 'navigation',
            children: [
              _widgetbook.WidgetbookComponent(
                name: 'BottomNavBar',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Default',
                    builder:
                        _widgetbook_catalog_use_cases_elements_navigation_bottom_nav_bar_use_case
                            .bottomNavBarDefault,
                  ),
                ],
              ),
            ],
          ),
          _widgetbook.WidgetbookFolder(
            name: 'typography',
            children: [
              _widgetbook.WidgetbookComponent(
                name: 'DisplayLarge',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Scale',
                    builder:
                        _widgetbook_catalog_use_cases_elements_typography_typography_use_case
                            .typographyScale,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'FormattedDate',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Custom pattern',
                    builder:
                        _widgetbook_catalog_use_cases_elements_typography_formatted_date_use_case
                            .formattedDateCustomPattern,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Default',
                    builder:
                        _widgetbook_catalog_use_cases_elements_typography_formatted_date_use_case
                            .formattedDateDefault,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      _widgetbook.WidgetbookFolder(
        name: 'wizard',
        children: [
          _widgetbook.WidgetbookComponent(
            name: 'WizardScaffold',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'Default',
                builder:
                    _widgetbook_catalog_use_cases_wizard_wizard_scaffold_use_case
                        .wizardScaffoldDefault,
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  _widgetbook.WidgetbookFolder(
    name: 'material',
    children: [
      _widgetbook.WidgetbookComponent(
        name: 'ThemeData',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Type scale',
            builder:
                _widgetbook_catalog_use_cases_style_guide_typography_scale_use_case
                    .typographyScaleUseCase,
          ),
        ],
      ),
    ],
  ),
];
