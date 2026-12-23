pragma Singleton

import QtQuick

// Shared 14-color theme. Defaults come from Tokens (dark or light by
// `variant`); `apply(colors)` replaces the whole override set and `reset()`
// restores the defaults. Keys that `colors` omits fall back to the defaults,
// except `elevated` and `faintForeground`, which user themes never carry.

QtObject {
  id: root

  property string variant: "dark"
  property var overrides: ({})
  property bool pristine: true

  function apply(colors) {
    overrides = colors ?? ({});
    pristine = false;
  }

  function reset() {
    overrides = ({});
    pristine = true;
  }

  function tokens() {
    return variant === "light" ? Tokens.light : Tokens.dark;
  }

  readonly property color primary: overrides.primary ?? tokens().accent.primary
  readonly property color secondary: overrides.secondary ?? tokens().accent.success
  readonly property color tertiary: overrides.tertiary ?? tokens().accent.info
  readonly property color neutral: overrides.neutral ?? tokens().surface.raised
  readonly property color background: overrides.background ?? tokens().surface.base
  readonly property color surface: overrides.surface ?? tokens().surface.raised
  readonly property color elevated: overrides.elevated ?? (pristine ? tokens().surface.elevated : Qt.tint(surface, Qt.alpha(foreground, 0.027)))
  readonly property color border: overrides.border ?? tokens().surface.border
  readonly property color outline: overrides.outline ?? tokens().surface.outline
  readonly property color primaryForeground: overrides.primaryForeground ?? tokens().accent.onPrimary
  readonly property color foreground: overrides.foreground ?? tokens().text.primary
  readonly property color mutedForeground: overrides.mutedForeground ?? tokens().text.muted
  readonly property color faintForeground: overrides.faintForeground ?? (pristine ? tokens().text.faint : Qt.alpha(mutedForeground, 0.7))
  readonly property color success: overrides.success ?? tokens().accent.success
  readonly property color warning: overrides.warning ?? tokens().accent.warning
  readonly property color destructive: overrides.destructive ?? tokens().accent.error
}
