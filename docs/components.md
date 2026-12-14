# Component catalog

Shared QML in `qml/`: two singletons and seven controls. Every control reads
its colors from `Theme` and its timing from `Motion`; no file holds a hex
literal. An app uses them through one directory symlink:

```qml
import "ui" as Ui // ui -> vendor/noir-ui/qml
Ui.Theme.apply({ primary: "#112233" })
Ui.Motion.configure({ reduce: false, speed: 1, surfaces: {} })
```

## Contracts

`Theme` holds 14 colors: `primary` (`accent.primary`), `secondary`
(`accent.success`), `tertiary` (`accent.info`), `neutral` (`surface.raised`),
`background` (`surface.base`), `surface` (`surface.raised`), `elevated`
(`surface.elevated`), `border` (`surface.border`), `foreground`
(`text.primary`), `mutedForeground` (`text.muted`), `faintForeground`
(`text.faint`), `success` (`accent.success`), `warning` (`accent.warning`),
`destructive` (`accent.error`). `variant` is `"dark"` by default. `"light"`
switches the defaults to `Tokens.light`. `apply(colors)` replaces the whole
override set. `reset()` restores the defaults. Without `apply`, `elevated`
is `surface.elevated`. After one, it derives from `surface`. The same split
applies to `faintForeground` and `mutedForeground`.

`Motion` holds the six token numbers plus `pulseMs` 900, with `speed(surface)`,
`duration(baseMs, surface)` and `stagger(index, stepMs, surface)`.
`configure({ reduce, speed, surfaces })` matches the shell `Config.motion`
shape; the default is no reduction at speed 1.

## Theme

Singleton with the 14 colors, `variant`, `apply(colors)` and `reset()`.
Reads `Tokens.dark` or `Tokens.light`.

```qml
Ui.Theme.apply({ primary: "#112233" })
Ui.Theme.reset()
Text { color: Ui.Theme.foreground }
```

## Motion

Singleton with the seven numbers, `configure(settings)`, `speed`,
`duration` and `stagger`. Reads `Tokens` and `qml/lib/motion.js`.

```qml
Ui.Motion.configure(Config.motion)
Behavior on x { NumberAnimation {
  duration: Ui.Motion.duration(160, "panel") } }
```

## Icon

Lucide glyph tinted with a theme color through `Qt5Compat.GraphicalEffects`
`OpacityMask` (needs the `qt6-5compat` package at run time). Properties:
`name` (kebab-case), `tint` (default `Theme.foreground`), `imageStatus`
(test hook). Renders nothing when the name is missing or unknown and warns
`noir-ui: icon <name> not found` once per instance. Reads
`Theme.foreground`.

```qml
Ui.Icon { name: "moon"; tint: Ui.Theme.foreground }
```

## Toggle

Small on/off switch (36 by 24 px hit area, 14 px knob). Inherits
`AbstractButton`: `checked`, `text`, keyboard, focus and accessible name stay
as the platform gives them. Reads `Theme.primary`, `Theme.border`,
`Theme.background`, `Theme.foreground` and `Motion`.

```qml
Ui.Toggle { checked: true; onToggled: apply() }
```

## Slider

Horizontal slider (24 px hit height). Properties: `accessibleName`,
`accessibleDescription` (default `""`, then the screen reader hears the
value as a percent), `keyStep` (default 0.05, also the `stepSize`). Reads
`Theme.border`, `Theme.primary` and `Motion`.

```qml
Ui.Slider { value: 0.5; onMoved: setVolume(value) }
```

## StateRow

Status block with an optional icon, message, detail and action button.
Properties: `iconName`, `iconTint`, `spinning`, `message`, `detail`,
`actionLabel`, `actionEnabled`, `emphasizeAction`. Signal:
`actionTriggered`. The detail text shows only when `detail` is not empty.
Reads `Theme.elevated`, `Theme.foreground`, `Theme.mutedForeground`,
`Theme.border`, `Theme.primary` and `Motion`.

```qml
Ui.StateRow { message: "Muted"; detail: "Off"
  actionLabel: "Unmute"; onActionTriggered: unmute() }
```

## PanelStateCard

Compact card with an icon, a message and an action pill. Properties:
`iconName`, `iconTint`, `message`, `actionLabel`, `actionEnabled`,
`accentBorder`, `spinning`. Signal: `actionTriggered`. Reads
`Theme.elevated`, `Theme.border`, `Theme.foreground` and `Motion`.

```qml
Ui.PanelStateCard { message: "No signal"; actionLabel: "Retry"
  onActionTriggered: retry() }
```

## PanelPill

Pill button with an icon and a label (30 px tall). Properties: `iconName`,
`iconTint`, `label`, `accentBorder`. Reads `Theme.neutral`,
`Theme.elevated`, `Theme.foreground`, `Theme.primary` and `Theme.border`.

```qml
Ui.PanelPill { iconName: "power"; label: "Shut down"
  onClicked: shutDown() }
```

## PanelSection

Titled card that stacks any content. Properties: `title`,
`sectionContent` (default alias). Reads `Theme.elevated`,
`Theme.border` and `Theme.mutedForeground`.

```qml
Ui.PanelSection { title: "Audio"
  Ui.Toggle { checked: true } }
```
