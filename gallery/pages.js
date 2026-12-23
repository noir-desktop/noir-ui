.pragma library

var GROUPS = [
  { label: "Reference", pages: ["foundations", "theme", "shape"] },
  { label: "Components", pages: ["controls", "panels"] },
  { label: "Assets & behavior", pages: ["icons", "motion"] }
];

var PAGES = [
  { id: "foundations", label: "Foundations", file: "FoundationsPage.qml", icon: "layout-grid",
    title: "Foundations", description: "The color, type and spacing behind every Noir surface.",
    anchors: ["Color", "Typography", "Spacing", "Radius", "ANSI palette"], covers: [] },
  { id: "theme", label: "Theme", file: "ThemeScreenPage.qml", icon: "sun",
    title: "Theme", description: "Compare the Terminal Noir variants on the same components.",
    anchors: ["Live preview", "Paper colors"], covers: [] },
  { id: "shape", label: "Shape", file: "ShapePage.qml", icon: "app-window",
    title: "Shape", description: "Corner radii and frame ring limits shared across QML and GTK.",
    anchors: ["Frame corner", "Card", "Pill", "Frame border"], covers: [] },
  { id: "controls", label: "Controls", file: "ControlsPage.qml", icon: "settings",
    title: "Controls", description: "Switches, sliders and actions, with every state visible.",
    anchors: ["Avatar", "TextField", "Button", "IconButton", "Chip", "Select", "SegmentedControl", "Row", "Card", "Toggle", "Slider", "PanelPill"],
    covers: ["Avatar", "TextField", "Button", "IconButton", "Chip", "Select", "SegmentedControl", "Row", "Card", "Toggle", "Slider", "PanelPill"] },
  { id: "panels", label: "Panels", file: "PanelsPage.qml", icon: "app-window",
    title: "Panels", description: "Group controls and show what a surface needs from the user.",
    anchors: ["StateRow", "PanelStateCard", "PanelSection"],
    covers: ["StateRow", "PanelStateCard", "PanelSection"] },
  { id: "icons", label: "Icons", file: "IconsScreenPage.qml", icon: "asterisk",
    title: "Icons", description: "Browse the Lucide glyphs bundled with Noir UI.",
    anchors: ["Icon library", "Icon"], covers: ["Icon"] },
  { id: "motion", label: "Motion", file: "MotionScreenPage.qml", icon: "audio-waveform",
    title: "Motion", description: "Preview Noir transitions and tune how quickly they play.",
    anchors: ["Transitions", "Curves", "Presets", "Timing tokens"],
    covers: ["Reveal", "EaseNumber", "EaseColor"] }
];
