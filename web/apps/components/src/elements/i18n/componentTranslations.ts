/**
 * English defaults for strings the shared components render themselves
 * (`components.<component>.<key>`). Components read these
 * through the dictionary and fall back to this table, so they render sensibly
 * in an app that has not copied the keys; an app overrides or translates them
 * by defining the same keys in its own translations.
 */
export const componentTranslations: Record<string, string> = {
  'components.updatedIndicator.justNow': 'Updated just now',
  'components.updatedIndicator.secondsAgo': 'Updated {{count}}s ago',
  'components.updatedIndicator.minutesAgo': 'Updated {{count}} min ago',
  'components.updatedIndicator.hoursAgo': 'Updated {{count}}h ago',
};
