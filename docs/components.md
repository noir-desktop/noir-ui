# Component catalog

Shared QML in `qml/`: two singletons and fourteen controls. Every control reads
its colors from `Theme` and its timing from `Motion`; no file holds a hex
literal. An app uses them through one directory symlink:

```qml
import "ui" as Ui // ui -> vendor/noir-ui/qml
Ui.Theme.apply({ primary: "#112233" })
Ui.Motion.configure({ reduce: false, speed: 1, surfaces: {} })
```

## Contracts

`Theme` holds 16 colors: `primary` (`accent.primary`), `secondary`
(`accent.success`), `tertiary` (`accent.info`), `neutral` (`surface.raised`),
`background` (`surface.base`), `surface` (`surface.raised`), `elevated`
(`surface.elevated`), `border` (`surface.border`), `outline`
(`surface.outline`), `primaryForeground` (text on primary fills, from
`accent.onPrimary`; QML reserves `on*` names for signal handlers, so the
token key stays `onPrimary`), `foreground`
(`text.primary`), `mutedForeground` (`text.muted`), `faintForeground`
(`text.faint`), `success` (`accent.success`), `warning` (`accent.warning`),
`destructive` (`accent.error`). `variant` is `"dark"` by default. `"light"`
switches the defaults to `Tokens.light`. `apply(colors)` replaces the whole
override set. `reset()` restores the defaults. Without `apply`, `elevated`
is `surface.elevated`. After one, it derives from `surface`. The same split
applies to `faintForeground` and `mutedForeground`.

`Motion` holds the token numbers (`riseDistance`, `blendMs`, `popoverEnterMs`, `tabSlideMs`, `fadeMs`, `cascadeStepMs`, `enterMs`, `exitMs`, `hoverMs`, `overshoot`, `springStiffness`, `springDamping`, `springMass`, `pulseMs` 900) and the six-number Bezier curves (`curveOut`, `curveIn`, `curveInOut`), with `speed(surface)`,
`duration(baseMs, surface)` and `stagger(index, stepMs, surface)`.
`configure({ reduce, speed, surfaces })` matches the shell `Config.motion`
shape; the default is no reduction at speed 1.

`Tokens` also exposes the ten shape integers from `tokens/shape.json`: `radiusFrame` (26), `radiusCard` (16), `radiusPill` (9999), `frameBorder` (8), `frameBorderMax` (24), `frameRadiusMax` (40), `rowHeight` (48), `rowRadius` (12), `cardPadding` (16) and `cardSpacing` (8). `Button` and `IconButton`, `Slider` track and `StateRow` action button use `Tokens.radiusPill`; `Row` uses `Tokens.rowHeight` and `Tokens.rowRadius`; `Card` uses `Tokens.radiusCard`, `Tokens.cardPadding` and `Tokens.cardSpacing`; `StateRow` row, `PanelStateCard` and `PanelSection` keep `12`; `Toggle` and `Slider` thumb/focus ring keep their fixed circle radii.

## Theme

Singleton with the 16 colors, `variant`, `apply(colors)` and `reset()`.
Reads `Tokens.dark` or `Tokens.light`.

```qml
Ui.Theme.apply({ primary: "#112233" })
Ui.Theme.reset()
Text { color: Ui.Theme.foreground }
```

## Motion

Singleton with the timing tokens (`enterMs`, `exitMs`, `hoverMs`, `fadeMs`, `blendMs`, `popoverEnterMs`, `tabSlideMs`, `cascadeStepMs`, `riseDistance`, `pulseMs`), overshoot and spring numbers (`overshoot`, `springStiffness`, `springDamping`, `springMass`), and six-number Bezier arrays (`curveOut`, `curveIn`, `curveInOut`), plus `configure(settings)`, `speed`, `duration` and `stagger`. Reads `Tokens` and `qml/lib/motion.js`.

```qml
Ui.Motion.configure(Config.motion)
Behavior on x { Ui.EaseNumber { kind: "hover"; surface: "panel" } }
```

## Reveal

Fades and translates its children along one axis without relayouting the parent. Properties: `shown` (default `false`), `surface` (default `"panel"`), `axis` (`"x"` or `"y"`, default `"y"`), `distance` (default `Motion.riseDistance`), `delayIndex` (default `0`), `useAnimators` (default `true`), `holder` (alias), `settled` (readonly), `progress` (readonly, 0 to 1), `lastPlan` (readonly). Signal: `finished()`. Reads `Motion`.

```qml
Ui.Reveal {
  shown: panel.open
  surface: "panel"
  delayIndex: index
  Text { text: modelData }
}
```

## EaseNumber

`NumberAnimation` preset bound to `Motion` tokens and per-surface speed. Properties: `kind` (`"enter"`, `"exit"`, `"hover"`, default `"enter"`), `surface` (default `"panel"`), `playful` (default `false`, uses `Easing.OutBack` with `Motion.overshoot`), `easingType` (readonly). Reads `Motion`.

```qml
Behavior on x {
  Ui.EaseNumber { kind: "enter"; playful: true; surface: "panel" }
}
```

## EaseColor

`ColorAnimation` preset bound to `Motion` tokens and per-surface speed. Properties: `kind` (`"enter"`, `"exit"`, `"hover"`, default `"enter"`), `surface` (default `"panel"`), `easingType` (readonly). Reads `Motion`.

```qml
Behavior on color {
  Ui.EaseColor { kind: "hover"; surface: "panel" }
}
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

## TextField

Single-line input (32 px tall, Inter 13). Properties: `variant`
(`"outlined"` with an 8 px radius, `"embedded"` as a pill with a leading
icon and no rest border), `iconName`, `error` (destructive border at rest),
`clearable` (shows an `x` button that clears without losing focus). The
`"pill"` variant is the 44 px sign-in field: a 1 px border (`Theme.border` at
rest, `Theme.primary` on focus, `Theme.destructive` on `error`), a 16 px
leading icon and an optional 28 px round action. Set `actionIcon` to show it,
`actionEnabled` to turn it from the dim border fill into the primary fill, and
`actionName` for its accessible name; it emits `actionTriggered`.
`Accessible.name` defaults to `placeholderText`. Reads `Theme.elevated`,
`Theme.outline`, `Theme.primary`, `Theme.destructive`,
`Theme.mutedForeground` and `Theme.primaryForeground`.

```qml
Ui.TextField { placeholderText: "Search"; variant: "embedded"; iconName: "search" }
Ui.TextField {
  variant: "pill"; iconName: "lock"; placeholderText: "Enter your password"
  echoMode: TextInput.Password
  actionIcon: "arrow-up"; actionName: "Sign in"; actionEnabled: text !== ""
  onActionTriggered: signIn()
}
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
value as a percent), `keyStep` (default 0.05, also the `stepSize`). The
fill keeps a width animation (documented exception: scaling a 6 px bar
distorts its rounded ends, and it holds no text) using `EaseNumber`
(`kind: "hover"`). Reads `Theme.border`, `Theme.primary` and `Motion`.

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

## Button

Frame pill action (28 px `sm`, 32 px `md`; `primary` is 32 px by default).
Properties: `variant` (`"default"`, `"selected"`, `"primary"`, `"ghost"`),
`size`, `iconName`, `iconTint`, `label`, `accessibleName` (default
`label`); `checkable` and `checked` toggle on click like the platform
button. Rests on `Theme.border`, hovers with a foreground tint, presses
into `Theme.neutral`; `selected` tints primary at 18%, `primary` fills
with it and sets the text to `Theme.primaryForeground`. Icon-only buttons
are circular. Reads `Theme` and `Motion`.

```qml
Ui.Button { variant: "primary"; label: "Done"; onClicked: save() }
```

## IconButton

Circular icon-only action (28 px `sm`, 32 px `md`) with the Button fill
and focus ring. `accessibleName` is required: the file does not load
without it. Reads `Theme` and `Motion`.

```qml
Ui.IconButton { iconName: "x"; accessibleName: "Clear" }
```

## Tooltip

`IconButton` already carries one: it shows `accessibleName` (or `tooltipText`) on hover; set `tooltipPlacement` or `tooltipEnabled: false` to change it.

Dark label for controls that have no text of their own. Declare it inside
the control: it fills that control, waits `delay` ms (400) after the pointer
arrives, then grows out of the control's edge with a small overshoot and
fades out fast. A press, leaving the control, `active: false` or an empty
`text` hide it, and `Motion` speed 0 makes it instant. `placement` is
`bottom` (default), `top`, `left` or `right`; `show()` and `hide()` drive it
by hand. The label is `Theme.background` with a `Theme.border` hairline.

`rows` (`[{ label, value }]`) replaces `text` with label/value lines, for
items that report several values. With `manual: true` one tooltip serves
many items: call `requestShow(item, key)` on hover, `scheduleHide(item)` on
leave, `showNow(item, key)` for keyboard focus and `hideNow()` on click; while open it slides to the next item
instead of reopening. `currentKey` holds the key of the item shown,
`hideDelay` (220) the grace before it closes, and the card stays inside the
window (4 px margin).

```qml
Ui.IconButton {
  iconName: "wifi"; accessibleName: "Wi-Fi"
  Ui.Tooltip { text: "Wi-Fi"; placement: "bottom" }
}
```

## Chip

Checkable Button pill (28 px). `checked` is canonical and `selected` is
its alias; checked applies the selected variant. Reads `Theme` and
`Motion`.

```qml
Ui.Chip { label: "Filter"; checked: true }
```

## Select

Inline select (closed pill 28 px; the open list pushes content down, never
a `Popup`). `model` holds strings or objects; `textRole` (default `""`) and
`valueRole` (default `""`) pick the label and the value. `currentIndex`,
`currentValue`, `accessibleName`, `open` and `highlight`; signal
`activated(int index)`. Objects may carry a `badge` shown at the right.
Escape closes without change. Reads `Theme` and `Motion`.

```qml
Ui.Select { model: ["a", "b"]; onActivated: index => pick(index) }
```

## SegmentedControl

Row of option pills with exactly one value active. `model` holds
`{value, label}` objects; `currentValue`, `accessibleName`, `enabled`;
signals `activated(int index)` and `picked(string value)`. Roving focus:
Left and Right move the focus, Enter and Space choose. Reads `Theme` and
`Motion`.

```qml
Ui.SegmentedControl { model: [{ value: "a", label: "Day" }]; onPicked: value => set(value) }
```

## Row

Elevated settings line, at least 48 px high with a 12 px radius. `iconName`,
`label`, `description`, `descriptionMono`, `errorText` and the default
`control` slot on the right. Title 14/19, description 12/17 in
`Theme.mutedForeground`. Uses `Tokens.rowHeight` and `Tokens.rowRadius`.

```qml
Ui.Row { label: "Wi-Fi"; description: "Connected"; Ui.Toggle {} }
```

## Card

Raised surface grouping rows under a title. `title`, `headerAction` slot
and the default slot for rows; 16 px padding, 8 px spacing, 16 px radius.
Uses `Tokens.cardPadding`, `Tokens.cardSpacing` and `Tokens.radiusCard`.

```qml
Ui.Card { title: "Appearance"; Ui.Row { label: "Theme" } }
```

## PanelSection

Titled card that stacks any content. Properties: `title`,
`sectionContent` (default alias). Reads `Theme.elevated`,
`Theme.border` and `Theme.mutedForeground`.

```qml
Ui.PanelSection { title: "Audio"
  Ui.Toggle { checked: true } }
```
