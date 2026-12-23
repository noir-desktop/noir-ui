//! Gallery example for the shared tokens, icons and stylesheet.
//!
//! Run from `rust/` in a graphical session:
//! `cargo run --example gallery -- [--css <file>] [--variant dark|light]`.
//! With `--css` the gallery renders an app stylesheet template with the
//! token tables and restyles live on every save; without it the built-in
//! `gallery.css` styles the sample widgets.

use std::cell::{Cell, RefCell};
use std::path::{Path, PathBuf};
use std::rc::Rc;

use gtk4::gdk_pixbuf::Pixbuf;
use gtk4::gio;
use gtk4::glib;
use gtk4::prelude::*;
use gtk4::{gdk, Application, ApplicationWindow, CssProvider};
use noir_ui::css::{self, Variant};
use noir_ui::icons;

const BUILTIN_CSS: &str = include_str!("gallery.css");

fn chrome_stylesheet(variant: Variant) -> String {
    let mut chrome = css::primitives(variant);
    chrome.push_str(&css::render(BUILTIN_CSS, variant, &[]));
    for (selector, variant) in [
        (".preview-noir", Variant::Dark),
        (".preview-paper", Variant::Light),
    ] {
        let preview = r#"
.preview { background: {{surface_raised}}; border-color: {{surface_border}}; }
.preview .gallery-preview-title, .preview .gallery-label { color: {{text_primary}}; }
.preview .gallery-muted { color: {{text_muted}}; }
.preview .gallery-status { background: {{surface_elevated}}; border-color: {{surface_border}}; }
.preview switch:checked { background: {{accent_primary}}; border-color: {{accent_primary}}; }
.preview switch:checked slider { background: {{accent_onPrimary}}; }
"#;
        chrome.push_str(&css::render(
            &preview.replace(".preview", selector),
            variant,
            &[],
        ));
    }
    chrome
}

/// Command line: an optional `--css <file>` template and `--variant`.
fn parse_args() -> (Option<PathBuf>, Variant) {
    let mut css: Option<PathBuf> = None;
    let mut variant = Variant::Dark;
    let mut rest = std::env::args().skip(1);
    while let Some(arg) = rest.next() {
        match arg.as_str() {
            "--css" => {
                if let Some(path) = rest.next() {
                    css = Some(PathBuf::from(path));
                }
            }
            "--variant" => {
                if let Some(name) = rest.next() {
                    variant = match name.as_str() {
                        "light" => Variant::Light,
                        _ => Variant::Dark,
                    };
                }
            }
            _ => {}
        }
    }
    (css, variant)
}

/// Stylesheet for the variant: the `--css` file rendered, or the built-in
/// template. An unreadable file is one error line for the caller to print.
fn stylesheet_text(css: Option<&Path>, variant: Variant) -> Result<String, String> {
    match css {
        Some(path) => std::fs::read_to_string(path)
            .map(|template| css::render(&template, variant, &[]))
            .map_err(|_| format!("noir-ui gallery: cannot read {}", path.display())),
        None => Ok(css::render(BUILTIN_CSS, variant, &[])),
    }
}

/// Token rows of the variant, sorted by placeholder name.
fn swatch_rows(variant: Variant) -> Vec<(String, String)> {
    let mut rows: Vec<(String, String)> = css::tokens(variant)
        .iter()
        .map(|(key, value)| ((*key).to_string(), (*value).to_string()))
        .collect();
    rows.sort_by(|a, b| a.0.cmp(&b.0));
    rows
}

/// Value of one placeholder, used for the icon tint buttons.
fn token_value(variant: Variant, key: &str) -> String {
    css::tokens(variant)
        .iter()
        .find(|(name, _)| *name == key)
        .map(|(_, value)| (*value).to_string())
        .unwrap_or_else(|| "#FFFFFF".to_string())
}

/// Renders one icon SVG tinted with `color`, adapted from the launcher.
fn icon_texture(svg: &str, color: &str, size: i32) -> Option<gdk::Texture> {
    let tinted = svg.replace("currentColor", color);
    let stream = gio::MemoryInputStream::from_bytes(&glib::Bytes::from_owned(tinted.into_bytes()));
    Pixbuf::from_stream_at_scale(&stream, size, size, true, gio::Cancellable::NONE)
        .ok()
        .map(|pixbuf| gdk::Texture::for_pixbuf(&pixbuf))
}

struct Gallery {
    css_path: Option<PathBuf>,
    variant: Cell<Variant>,
    provider: CssProvider,
    app_provider: CssProvider,
    rendered_css: gtk4::TextBuffer,
    monitor: RefCell<Option<gio::FileMonitor>>,
}

impl Gallery {
    fn apply_style(&self) {
        let variant = self.variant.get();
        self.provider.load_from_data(&chrome_stylesheet(variant));
        let Some(path) = self.css_path.as_deref() else {
            self.rendered_css
                .set_text(&css::render(BUILTIN_CSS, variant, &[]));
            return;
        };
        match stylesheet_text(Some(path), variant) {
            Ok(css) => {
                self.app_provider.load_from_data(&css);
                self.rendered_css.set_text(&css);
            }
            Err(line) => {
                eprintln!("{line}");
                if self.rendered_css.char_count() == 0 {
                    self.rendered_css
                        .set_text(&css::render(BUILTIN_CSS, variant, &[]));
                }
            }
        }
    }

    fn watch_file(&self) {
        let Some(path) = self.css_path.clone() else {
            return;
        };
        let file = gio::File::for_path(path);
        let monitor = file
            .monitor_file(gio::FileMonitorFlags::WATCH_MOVES, gio::Cancellable::NONE)
            .ok();
        *self.monitor.borrow_mut() = monitor;
    }
}

/// Hex color for a swatch: hex values pass through, `r, g, b` rows convert.
fn swatch_hex(value: &str) -> Option<String> {
    if let Some(hex) = value.strip_prefix('#') {
        return (hex.len() == 6).then(|| value.to_string());
    }
    let parts: Vec<&str> = value.split(',').map(str::trim).collect();
    if parts.len() == 3 {
        if let (Ok(red), Ok(green), Ok(blue)) = (
            parts[0].parse::<u8>(),
            parts[1].parse::<u8>(),
            parts[2].parse::<u8>(),
        ) {
            return Some(format!("#{red:02X}{green:02X}{blue:02X}"));
        }
    }
    None
}

fn horizontal(spacing: i32) -> gtk4::Box {
    gtk4::Box::new(gtk4::Orientation::Horizontal, spacing)
}

fn vertical(spacing: i32) -> gtk4::Box {
    gtk4::Box::new(gtk4::Orientation::Vertical, spacing)
}

fn label(text: &str, style: &str) -> gtk4::Label {
    let label = gtk4::Label::new(Some(text));
    label.set_xalign(0.0);
    label.add_css_class(style);
    label
}

fn glyph(name: &str, color: &str, size: i32) -> gtk4::Image {
    let svg = icons::ICONS.iter().find(|(entry, _)| *entry == name);
    let texture = svg.and_then(|(_, svg)| icon_texture(svg, color, size));
    gtk4::Image::from_paintable(texture.as_ref())
}

fn screen(title: &str, description: &str) -> gtk4::Box {
    let page = vertical(22);
    page.add_css_class("gallery-page");
    let header = vertical(8);
    header.append(&label(
        &format!("Design system  ›  {title}"),
        "gallery-muted",
    ));
    header.append(&label(title, "gallery-title"));
    let description = label(description, "gallery-description");
    description.set_wrap(true);
    header.append(&description);
    page.append(&header);
    page
}

fn section_links(page: &gtk4::Box, entries: &[(&str, &gtk4::Box)]) {
    let links = horizontal(16);
    links.add_css_class("gallery-section-links");
    for (title, target) in entries {
        let link = gtk4::ToggleButton::with_label(title);
        if let Some(first) = links.first_child().and_downcast::<gtk4::ToggleButton>() {
            link.set_group(Some(&first));
        } else {
            link.set_active(true);
        }
        link.add_css_class("gallery-section-link");
        let page = page.downgrade();
        let target = target.downgrade();
        link.connect_toggled(move |link| {
            if !link.is_active() {
                return;
            }
            let (Some(page), Some(target)) = (page.upgrade(), target.upgrade()) else {
                return;
            };
            let Some(scroller) = page
                .ancestor(gtk4::ScrolledWindow::static_type())
                .and_downcast::<gtk4::ScrolledWindow>()
            else {
                return;
            };
            if let Some(bounds) = target.compute_bounds(&page) {
                let adjustment = scroller.vadjustment();
                adjustment.set_value(
                    f64::from(bounds.y()).min(adjustment.upper() - adjustment.page_size()),
                );
            }
        });
        links.append(&link);
    }
    page.insert_child_after(&links, page.first_child().as_ref());
}

fn scroll_page(page: &gtk4::Box) -> gtk4::Widget {
    let scroll = gtk4::ScrolledWindow::new();
    scroll.set_policy(gtk4::PolicyType::Never, gtk4::PolicyType::Automatic);
    scroll.set_child(Some(page));
    scroll.upcast()
}

fn section(page: &gtk4::Box, title: &str, description: &str) -> gtk4::Box {
    let section = section_content(title, description);
    page.append(&section);
    section
}

fn section_content(title: &str, description: &str) -> gtk4::Box {
    let section = vertical(9);
    section.append(&label(title, "gallery-section"));
    if !description.is_empty() {
        let description = label(description, "gallery-muted");
        description.set_wrap(true);
        section.append(&description);
    }
    section
}

fn specimen(text: &str, widget: &impl IsA<gtk4::Widget>) -> gtk4::Box {
    let cell = vertical(6);
    cell.set_hexpand(true);
    let stage = horizontal(0);
    stage.add_css_class("gallery-stage");
    widget.set_hexpand(true);
    widget.set_halign(gtk4::Align::Center);
    widget.set_valign(gtk4::Align::Center);
    stage.append(widget);
    cell.append(&stage);
    cell.append(&label(text, "gallery-caption"));
    cell
}

fn swatch(value: &str, height: i32) -> gtk4::DrawingArea {
    let area = gtk4::DrawingArea::new();
    area.set_content_height(height);
    area.add_css_class("gallery-swatch");
    if let Some(color) = swatch_hex(value).and_then(|hex| gdk::RGBA::parse(hex).ok()) {
        area.set_draw_func(move |_, cr, width, height| {
            let radius = 7.0;
            let (w, h) = (f64::from(width), f64::from(height));
            let a = std::f64::consts::FRAC_PI_2;
            cr.arc(w - radius, radius, radius, -a, 0.0);
            cr.arc(w - radius, h - radius, radius, 0.0, a);
            cr.arc(radius, h - radius, radius, a, 2.0 * a);
            cr.arc(radius, radius, radius, 2.0 * a, 3.0 * a);
            cr.close_path();
            cr.set_source_rgba(
                color.red().into(),
                color.green().into(),
                color.blue().into(),
                color.alpha().into(),
            );
            let _ = cr.fill();
        });
    }
    area
}

fn swatch_group(
    target: &gtk4::Box,
    title: &str,
    keys: &[(&str, &str)],
    variant: Variant,
    height: i32,
) {
    target.append(&label(title, "gallery-group-label"));
    let row = horizontal(12);
    row.set_homogeneous(true);
    for (name, key) in keys {
        let item = vertical(4);
        let value = token_value(variant, key);
        item.append(&swatch(&value, height));
        item.append(&label(name, "gallery-label"));
        item.append(&label(&value, "gallery-caption"));
        row.append(&item);
    }
    target.append(&row);
}

fn tokens_page(variant: Variant) -> gtk4::Widget {
    let page = screen(
        "Foundations",
        "The color, type and spacing behind every Noir surface.",
    );
    let colors = section(
        &page,
        "Color",
        "Use surface steps for depth and accents for meaning.",
    );
    swatch_group(
        &colors,
        "Surfaces",
        &[
            ("Base", "surface_base"),
            ("Raised", "surface_raised"),
            ("Elevated", "surface_elevated"),
            ("Border", "surface_border"),
            ("Outline", "surface_outline"),
            ("Selection", "surface_selection"),
        ],
        variant,
        66,
    );
    swatch_group(
        &colors,
        "Accents",
        &[
            ("Primary", "accent_primary"),
            ("Success", "accent_success"),
            ("Warning", "accent_warning"),
            ("Error", "accent_error"),
            ("Info", "accent_info"),
        ],
        variant,
        66,
    );
    swatch_group(
        &colors,
        "Text",
        &[
            ("Primary", "text_primary"),
            ("Muted", "text_muted"),
            ("Faint", "text_faint"),
        ],
        variant,
        36,
    );

    let scale = horizontal(32);
    scale.set_homogeneous(true);
    let typography = section_content(
        "Typography",
        "Inter for UI. JetBrains Mono for identifiers and code.",
    );
    let sample = vertical(8);
    sample.add_css_class("gallery-panel");
    sample.append(&label("Designed to stay readable.", "gallery-type-sample"));
    sample.append(&label(
        "color: var(--color-text-primary);",
        "gallery-caption",
    ));
    typography.append(&sample);
    let spacing = section_content("Spacing", "Use multiples of 4 px for layout.");
    let steps = horizontal(12);
    steps.add_css_class("gallery-panel");
    steps.set_homogeneous(true);
    for n in [4, 8, 12, 16, 24, 32] {
        let step = vertical(8);
        let bar = gtk4::Box::new(gtk4::Orientation::Horizontal, 0);
        bar.add_css_class("gallery-space-sample");
        bar.set_size_request(n, 16);
        bar.set_halign(gtk4::Align::Center);
        let value = label(&n.to_string(), "gallery-caption");
        value.set_halign(gtk4::Align::Center);
        step.append(&bar);
        step.append(&value);
        steps.append(&step);
    }
    spacing.append(&steps);
    scale.append(&typography);
    scale.append(&spacing);
    page.append(&scale);

    let radius = section(
        &page,
        "Radius",
        "Corners follow the shape and function of each element.",
    );
    let shapes = horizontal(12);
    shapes.set_homogeneous(true);
    for (name, n) in [
        ("Chip", 4),
        ("Control", 6),
        ("Surface", 8),
        ("Panel", 12),
        ("Large panel", 16),
        ("Pill", 999),
    ] {
        let sample = label(&format!("{n} px"), "gallery-shape");
        sample.set_xalign(0.5);
        sample.add_css_class(&format!("gallery-radius-{n}"));
        let cell = vertical(4);
        cell.append(&sample);
        cell.append(&label(name, "gallery-label"));
        shapes.append(&cell);
    }
    radius.append(&shapes);

    let ansi = section(
        &page,
        "ANSI palette",
        "Terminal colors for syntax and output.",
    );
    let names = [
        "black", "red", "green", "yellow", "blue", "magenta", "cyan", "white",
    ];
    for (title, group) in [("Normal", "normal"), ("Bright", "bright")] {
        let keys = names.map(|name| format!("ansi_{group}_{name}"));
        let pairs = names
            .iter()
            .zip(&keys)
            .map(|(&name, key)| (name, key.as_str()))
            .collect::<Vec<_>>();
        swatch_group(&ansi, title, &pairs, variant, 36);
    }
    section_links(
        &page,
        &[
            ("Color", &colors),
            ("Typography", &typography),
            ("Spacing", &spacing),
            ("Radius", &radius),
            ("ANSI palette", &ansi),
        ],
    );
    let all = gtk4::Expander::new(Some("All token values"));
    let list = vertical(4);
    for (key, value) in swatch_rows(variant) {
        list.append(&label(&format!("{key}  {value}"), "gallery-caption"));
    }
    all.set_child(Some(&list));
    page.append(&all);
    scroll_page(&page)
}

fn icons_page(variant: Variant) -> gtk4::Widget {
    let page = screen("Icons", "Browse the Lucide glyphs bundled with Noir UI.");
    let tools = horizontal(8);
    let search = gtk4::SearchEntry::builder()
        .placeholder_text("Filter icons by name")
        .hexpand(true)
        .build();
    search.add_css_class("noir-entry");
    search.update_property(&[gtk4::accessible::Property::Label("Filter icons by name")]);
    tools.append(&search);
    let foreground = gtk4::ToggleButton::with_label("Foreground");
    foreground.add_css_class("noir-chip");
    foreground.set_active(true);
    let accent = gtk4::ToggleButton::with_label("Accent");
    accent.add_css_class("noir-chip");
    accent.set_group(Some(&foreground));
    let error = gtk4::ToggleButton::with_label("Destructive");
    error.add_css_class("noir-chip");
    error.set_group(Some(&foreground));
    for button in [&foreground, &accent, &error] {
        tools.append(button);
    }
    let size = gtk4::Scale::with_range(gtk4::Orientation::Horizontal, 12.0, 48.0, 1.0);
    size.set_value(20.0);
    size.set_size_request(82, -1);
    size.update_property(&[gtk4::accessible::Property::Label("Icon size")]);
    let size_text = label("20 px", "gallery-caption");
    size_text.set_width_chars(5);
    tools.append(&label("Size", "gallery-muted"));
    tools.append(&size);
    tools.append(&size_text);
    page.append(&tools);

    let library = horizontal(12);
    let heading = label("Icon library", "gallery-section");
    heading.set_hexpand(true);
    let count = label("", "gallery-caption");
    library.append(&heading);
    library.append(&count);
    page.append(&library);
    let flow = gtk4::FlowBox::builder()
        .min_children_per_line(4)
        .max_children_per_line(6)
        .column_spacing(8)
        .row_spacing(8)
        .homogeneous(true)
        .selection_mode(gtk4::SelectionMode::None)
        .build();
    let empty = label("No icons match your search.", "gallery-muted");
    page.append(&flow);
    page.append(&empty);
    let tiles = icons::ICONS
        .iter()
        .map(|(name, svg)| {
            let tile = vertical(8);
            tile.set_valign(gtk4::Align::Center);
            let image = gtk4::Image::new();
            tile.append(&image);
            let caption = label(name, "gallery-caption");
            caption.set_xalign(0.5);
            caption.set_ellipsize(gtk4::pango::EllipsizeMode::End);
            tile.append(&caption);
            let child = gtk4::FlowBoxChild::new();
            child.set_focusable(false);
            child.add_css_class("gallery-icon-tile");
            child.set_child(Some(&tile));
            flow.insert(&child, -1);
            (name, svg, image, child)
        })
        .collect::<Vec<_>>();

    let refresh = Rc::new({
        let search = search.downgrade();
        let accent = accent.downgrade();
        let error = error.downgrade();
        let size = size.downgrade();
        move || {
            let (Some(search), Some(accent), Some(error), Some(size)) = (
                search.upgrade(),
                accent.upgrade(),
                error.upgrade(),
                size.upgrade(),
            ) else {
                return;
            };
            let key = if accent.is_active() {
                "accent_primary"
            } else if error.is_active() {
                "accent_error"
            } else {
                "text_primary"
            };
            let tint = token_value(variant, key);
            let n = size.value() as i32;
            let query = search.text().trim().to_ascii_lowercase();
            let mut visible = 0;
            for (name, svg, image, child) in &tiles {
                let matches = name.contains(&query);
                child.set_visible(matches);
                if matches {
                    image.set_paintable(icon_texture(svg, &tint, n).as_ref());
                    visible += 1;
                }
            }
            size_text.set_text(&format!("{n} px"));
            count.set_text(&format!("{visible} icons"));
            empty.set_visible(visible == 0);
        }
    });
    search.connect_search_changed({
        let refresh = refresh.clone();
        move |_| refresh()
    });
    size.connect_value_changed({
        let refresh = refresh.clone();
        move |_| refresh()
    });
    for button in [&foreground, &accent, &error] {
        let refresh = refresh.clone();
        button.connect_toggled(move |button| {
            if button.is_active() {
                refresh();
            }
        });
    }
    refresh();
    let usage = section(&page, "Icon", "Use the glyph name and a semantic tint.");
    usage.append(&label(
        "Ui.Icon { name: \"moon\"; tint: Ui.Theme.foreground }",
        "gallery-code",
    ));
    scroll_page(&page)
}

fn button(text: &str) -> gtk4::Button {
    let button = gtk4::Button::with_label(text);
    button.add_css_class("gallery-button");
    button
}

fn switch(name: &str, active: bool) -> gtk4::Switch {
    let switch = gtk4::Switch::new();
    switch.set_active(active);
    switch.update_property(&[gtk4::accessible::Property::Label(name)]);
    switch
}

fn controls_page() -> gtk4::Widget {
    let page = screen(
        "Controls",
        "Switches, sliders and actions, with every state visible.",
    );
    let toggles = section(&page, "Toggle", "Switch a setting between on and off.");
    let row = horizontal(12);
    row.set_homogeneous(true);
    for (title, active) in [
        ("Off", false),
        ("On", true),
        ("Disabled", false),
        ("Focus", true),
    ] {
        let widget = switch(title, active);
        widget.set_sensitive(title != "Disabled");
        if title == "Focus" {
            widget.add_css_class("gallery-focus-example");
        }
        row.append(&specimen(title, &widget));
    }
    toggles.append(&row);
    toggles.append(&label(
        "Ui.Toggle { checked: true; text: \"Reduce motion\" }",
        "gallery-code",
    ));

    let sliders = section(&page, "Slider", "Adjust a value within a fixed range.");
    let row = horizontal(12);
    row.set_homogeneous(true);
    for (title, value) in [("0%", 0.0), ("50%", 50.0), ("100%", 100.0), ("Focus", 50.0)] {
        let scale = gtk4::Scale::with_range(gtk4::Orientation::Horizontal, 0.0, 100.0, 5.0);
        scale.set_value(value);
        scale.set_size_request(108, -1);
        scale.update_property(&[gtk4::accessible::Property::Label("Volume")]);
        if title == "Focus" {
            scale.add_css_class("gallery-focus-example");
        }
        row.append(&specimen(title, &scale));
    }
    sliders.append(&row);
    sliders.append(&label(
        "Ui.Slider { value: 0.5; accessibleName: \"Volume\" }",
        "gallery-code",
    ));

    let pills = section(&page, "PanelPill", "Use a compact action inside a panel.");
    let row = horizontal(12);
    row.set_homogeneous(true);
    for title in ["Default", "Hover", "Accent", "Disabled", "Focus"] {
        let action = button("Shut down");
        action.add_css_class("gallery-pill");
        action.set_sensitive(title != "Disabled");
        match title {
            "Accent" => action.add_css_class("gallery-emphasis"),
            "Focus" => action.add_css_class("gallery-focus-example"),
            "Hover" => action.add_css_class("gallery-hover-example"),
            _ => {}
        }
        // The specimen represents a panel action without running a system command.
        action.connect_clicked(|button| {
            button.set_label(if button.label().as_deref() == Some("Shut down") {
                "Selected"
            } else {
                "Shut down"
            })
        });
        row.append(&specimen(title, &action));
    }
    pills.append(&row);
    pills.append(&label(
        "Ui.PanelPill { iconName: \"power\"; label: \"Shut down\" }",
        "gallery-code",
    ));

    section_links(
        &page,
        &[
            ("Toggle", &toggles),
            ("Slider", &sliders),
            ("PanelPill", &pills),
        ],
    );
    let form = section(
        &page,
        "GTK stylesheet samples",
        "Preview the controls styled by the loaded GTK stylesheet.",
    );
    let entries = horizontal(12);
    let entry = gtk4::Entry::builder()
        .placeholder_text("Text entry")
        .hexpand(true)
        .build();
    entry.add_css_class("noir-entry");
    let password = gtk4::PasswordEntry::builder()
        .placeholder_text("Password")
        .hexpand(true)
        .build();
    password.add_css_class("noir-entry");
    entries.append(&entry);
    entries.append(&password);
    form.append(&entries);
    let actions = horizontal(8);
    let plain = gtk4::Button::with_label("Plain");
    plain.add_css_class("noir-button");
    actions.append(&plain);
    let accent = gtk4::Button::with_label("Accent");
    accent.add_css_class("noir-button");
    accent.add_css_class("primary");
    actions.append(&accent);
    for name in ["One", "Two", "Three"] {
        let chip = gtk4::ToggleButton::with_label(name);
        chip.add_css_class("noir-chip");
        actions.append(&chip);
    }
    form.append(&actions);
    let progress = gtk4::ProgressBar::new();
    progress.set_fraction(0.5);
    progress.add_css_class("gallery-progress");
    form.append(&progress);
    scroll_page(&page)
}

#[derive(Clone, Copy)]
struct StatusExample {
    name: &'static str,
    message: &'static str,
    detail: &'static str,
    action: &'static str,
    icon: &'static str,
}

fn status_card(example: StatusExample, variant: Variant) -> gtk4::Box {
    let card = horizontal(8);
    card.add_css_class("gallery-status");
    if example.name == "Accent border" {
        card.add_css_class("gallery-emphasis");
    }
    if !example.icon.is_empty() {
        card.append(&glyph(
            example.icon,
            &token_value(variant, "text_muted"),
            16,
        ));
    }
    let copy = vertical(2);
    copy.set_hexpand(true);
    let message = label(example.message, "gallery-label");
    message.set_wrap(true);
    copy.append(&message);
    if !example.detail.is_empty() {
        let detail = label(example.detail, "gallery-caption");
        detail.set_wrap(true);
        copy.append(&detail);
    }
    card.append(&copy);
    if !example.action.is_empty() {
        let action = button(example.action);
        action.add_css_class("gallery-pill");
        action.set_sensitive(example.name != "Disabled action");
        if example.name == "Emphasized action" {
            action.add_css_class("gallery-emphasis");
        }
        action.connect_clicked(move |_| {
            let next = if message.text() == example.message {
                "Action selected"
            } else {
                example.message
            };
            message.set_text(next);
        });
        card.append(&action);
    }
    let cell = vertical(6);
    cell.append(&label(example.name, "gallery-caption"));
    cell.append(&card);
    cell
}

fn panel_section(title: Option<&str>) -> gtk4::Box {
    let panel = vertical(8);
    panel.add_css_class("gallery-status");
    if let Some(title) = title {
        panel.append(&label(title, "gallery-muted"));
    }
    let row = horizontal(8);
    let name = label("Microphone", "gallery-label");
    name.set_hexpand(true);
    row.append(&name);
    row.append(&switch("Microphone", true));
    panel.append(&row);
    panel
}

fn panels_page(variant: Variant) -> gtk4::Widget {
    let page = screen(
        "Panels",
        "Group controls and show what a surface needs from the user.",
    );
    let state_row = section(
        &page,
        "StateRow",
        "Show a status with optional detail and an action.",
    );
    let card = section(
        &page,
        "PanelStateCard",
        "Surface a panel-level status or recovery action.",
    );
    let rows = [
        (
            &state_row,
            [
                ("Message only", "Muted", "", "", ""),
                ("With detail", "Muted", "Microphone off", "", ""),
                (
                    "With action",
                    "No signal",
                    "Could not reach the network",
                    "Retry",
                    "wifi",
                ),
                ("Disabled action", "Update ready", "", "Install", ""),
                (
                    "Loading",
                    "Connecting",
                    "Waiting for the device",
                    "",
                    "refresh-cw",
                ),
                ("Emphasized action", "Low battery", "", "Save work", ""),
            ],
        ),
        (
            &card,
            [
                ("Plain", "No signal", "", "", ""),
                ("With action", "No network", "", "Retry", "wifi"),
                ("Disabled action", "Update ready", "", "Install", ""),
                (
                    "Accent border",
                    "Attention needed",
                    "",
                    "Review",
                    "circle-alert",
                ),
                ("Loading", "Syncing", "", "", "refresh-cw"),
                ("", "", "", "", ""),
            ],
        ),
    ];
    for (section, examples) in rows {
        for chunk in examples.chunks(3) {
            let row = horizontal(12);
            row.set_homogeneous(true);
            for &(name, message, detail, action, icon) in chunk {
                if name.is_empty() {
                    row.append(&horizontal(0));
                } else {
                    row.append(&status_card(
                        StatusExample {
                            name,
                            message,
                            detail,
                            action,
                            icon,
                        },
                        variant,
                    ));
                }
            }
            section.append(&row);
        }
    }
    state_row.append(&label(
        "Ui.StateRow { message: \"Muted\"; detail: \"Microphone off\" }",
        "gallery-code",
    ));
    card.append(&label(
        "Ui.PanelStateCard { message: \"No signal\"; actionLabel: \"Retry\" }",
        "gallery-code",
    ));
    let groups = section(
        &page,
        "PanelSection",
        "Group related content with an optional heading.",
    );
    let row = horizontal(12);
    row.set_homogeneous(true);
    for (name, title) in [("With heading", Some("Audio")), ("Without heading", None)] {
        let cell = vertical(6);
        cell.append(&label(name, "gallery-caption"));
        cell.append(&panel_section(title));
        row.append(&cell);
    }
    groups.append(&row);
    groups.append(&label(
        "Ui.PanelSection { title: \"Audio\" }",
        "gallery-code",
    ));
    section_links(
        &page,
        &[
            ("StateRow", &state_row),
            ("PanelStateCard", &card),
            ("PanelSection", &groups),
        ],
    );
    scroll_page(&page)
}

fn theme_page(state: &Gallery) -> gtk4::Widget {
    let page = screen(
        "Theme",
        "Compare the Terminal Noir variants on the same components.",
    );
    let preview = section(
        &page,
        "Live preview",
        "The theme changes the surfaces, text and states together.",
    );
    let pair = horizontal(16);
    pair.set_homogeneous(true);
    for (name, class, icon, variant) in [
        ("Noir", "preview-noir", "moon", Variant::Dark),
        ("Paper", "preview-paper", "sun", Variant::Light),
    ] {
        let cell = vertical(14);
        cell.add_css_class("gallery-panel");
        cell.add_css_class(class);
        let heading = horizontal(8);
        heading.append(&glyph(icon, &token_value(variant, "accent_primary"), 16));
        heading.append(&label(name, "gallery-preview-title"));
        cell.append(&heading);
        cell.append(&panel_section(Some("Audio")));
        pair.append(&cell);
    }
    preview.append(&pair);

    let colors = section(
        &page,
        "Paper colors",
        "Semantic roles keep their meaning across both variants.",
    );
    swatch_group(
        &colors,
        "Paper palette",
        &[
            ("Base", "surface_base"),
            ("Raised", "surface_raised"),
            ("Elevated", "surface_elevated"),
            ("Primary", "accent_primary"),
            ("Success", "accent_success"),
            ("Error", "accent_error"),
        ],
        Variant::Light,
        66,
    );

    let stylesheet = section(&page, "Rendered stylesheet", "");
    let view = gtk4::TextView::with_buffer(&state.rendered_css);
    view.set_editable(false);
    view.set_monospace(true);
    let scroll = gtk4::ScrolledWindow::builder()
        .min_content_height(160)
        .child(&view)
        .build();
    stylesheet.append(&scroll);
    scroll_page(&page)
}

fn preview_ms(base: u32, speed: f64, reduce: bool) -> u32 {
    if reduce || speed == 0.0 {
        0
    } else {
        (f64::from(base) / speed).round() as u32
    }
}

#[derive(Clone, Copy)]
struct Playback {
    started: i64,
    duration: i64,
    step: i64,
}

fn attach_replay(
    button: &gtk4::Button,
    stage: &gtk4::Box,
    samples: Vec<gtk4::Widget>,
    timing: Rc<Cell<(f64, bool)>>,
    rise: bool,
) {
    use noir_ui::tokens::motion;
    let playback = Rc::new(Cell::new(None::<Playback>));
    button.connect_clicked({
        let playback = playback.clone();
        let stage = stage.downgrade();
        move |_| {
            let Some(stage) = stage.upgrade() else {
                return;
            };
            let (speed, reduce) = timing.get();
            let duration = i64::from(preview_ms(motion::POPOVER_ENTER_MS, speed, reduce)) * 1000;
            let step = i64::from(preview_ms(motion::CASCADE_STEP_MS, speed, reduce)) * 1000;
            if playback
                .replace(Some(Playback {
                    started: glib::monotonic_time(),
                    duration,
                    step,
                }))
                .is_some()
            {
                return;
            }
            let playback = playback.clone();
            let samples = samples.clone();
            stage.add_tick_callback(move |_, clock| {
                let Some(run) = playback.get() else {
                    return glib::ControlFlow::Break;
                };
                let elapsed = clock.frame_time() - run.started;
                let mut running = false;
                for (index, item) in samples.iter().enumerate() {
                    let delay = if rise { 0 } else { index as i64 * run.step };
                    let progress = if run.duration == 0 {
                        1.0
                    } else {
                        ((elapsed - delay) as f64 / run.duration as f64).clamp(0.0, 1.0)
                    };
                    let eased = 1.0 - (1.0 - progress).powi(3);
                    item.set_opacity(eased);
                    if rise {
                        item.set_margin_top((motion::RISE_DISTANCE * (1.0 - eased)).round() as i32);
                    }
                    running |= progress < 1.0;
                }
                if running {
                    glib::ControlFlow::Continue
                } else {
                    playback.set(None);
                    glib::ControlFlow::Break
                }
            });
        }
    });
}

fn motion_page() -> gtk4::Widget {
    use noir_ui::tokens::motion;
    let page = screen(
        "Motion",
        "Preview Noir transitions and tune how quickly they play.",
    );
    let controls = horizontal(8);
    controls.add_css_class("gallery-panel");
    controls.append(&label("Playback speed", "gallery-label"));
    let timing = Rc::new(Cell::new((1.0_f64, false)));
    let first = gtk4::ToggleButton::with_label("0×");
    first.add_css_class("gallery-button");
    controls.append(&first);
    for (title, speed) in [("0×", 0.0), ("0.5×", 0.5), ("1×", 1.0), ("2×", 2.0)] {
        let option = if speed == 0.0 {
            first.clone()
        } else {
            let option = gtk4::ToggleButton::with_label(title);
            option.add_css_class("gallery-button");
            option.set_group(Some(&first));
            controls.append(&option);
            option
        };
        option.set_active(speed == 1.0);
        let timing = timing.clone();
        option.connect_toggled(move |option| {
            if option.is_active() {
                timing.set((speed, timing.get().1));
            }
        });
    }
    let gap = horizontal(0);
    gap.set_hexpand(true);
    controls.append(&gap);
    controls.append(&label("Reduce motion", "gallery-label"));
    let system_settings = gtk4::Settings::default();
    let reduced = system_settings
        .as_ref()
        .is_some_and(|settings| !settings.is_gtk_enable_animations());
    let reduce = switch("Reduce motion", reduced);
    if let Some(settings) = system_settings {
        settings.connect_gtk_enable_animations_notify({
            let reduce = reduce.downgrade();
            move |settings| {
                if let Some(reduce) = reduce.upgrade() {
                    reduce.set_active(!settings.is_gtk_enable_animations());
                }
            }
        });
    }
    timing.set((1.0, reduced));
    reduce.connect_active_notify({
        let timing = timing.clone();
        move |reduce| timing.set((timing.get().0, reduce.is_active()))
    });
    controls.append(&reduce);
    page.append(&controls);

    let transitions = section(
        &page,
        "Transitions",
        "Replay the entrance and the stagger at the selected speed.",
    );
    let pair = horizontal(16);
    pair.set_homogeneous(true);
    for (name, metric, rise) in [
        (
            "Rise and fade",
            format!(
                "{} px · {} ms",
                motion::RISE_DISTANCE,
                motion::POPOVER_ENTER_MS
            ),
            true,
        ),
        (
            "Stagger",
            format!("6 items · {} ms step", motion::CASCADE_STEP_MS),
            false,
        ),
    ] {
        let demo = vertical(12);
        demo.add_css_class("gallery-panel");
        let header = horizontal(4);
        let title = label(name, "gallery-preview-title");
        title.set_hexpand(true);
        header.append(&title);
        header.append(&label(&metric, "gallery-caption"));
        demo.append(&header);
        let stage = vertical(0);
        stage.add_css_class("gallery-motion-stage");
        let samples = horizontal(6);
        samples.set_valign(gtk4::Align::Center);
        samples.set_halign(gtk4::Align::Center);
        samples.set_vexpand(true);
        let nodes = if rise {
            vec![label("Panel preview", "gallery-motion-tile")]
        } else {
            (1..=6)
                .map(|n| label(&n.to_string(), "gallery-motion-tile"))
                .collect()
        };
        for sample in &nodes {
            samples.append(sample);
        }
        stage.append(&samples);
        demo.append(&stage);
        let replay = button("Replay");
        replay.set_halign(gtk4::Align::Start);
        replay.update_property(&[gtk4::accessible::Property::Label(&format!("Replay {name}"))]);
        attach_replay(
            &replay,
            &stage,
            nodes.into_iter().map(Cast::upcast).collect(),
            timing.clone(),
            rise,
        );
        demo.append(&replay);
        pair.append(&demo);
    }
    transitions.append(&pair);

    let tokens = section(
        &page,
        "Timing tokens",
        "The same timing values drive the previews and panel transitions.",
    );
    tokens.append(&label(motion::CURVE, "gallery-code"));
    let row = horizontal(24);
    row.set_homogeneous(true);
    for (name, time) in [
        ("Blend", motion::BLEND_MS),
        ("Panel entrance", motion::POPOVER_ENTER_MS),
        ("Tab slide", motion::TAB_SLIDE_MS),
        ("Fade", motion::FADE_MS),
        ("Cascade step", motion::CASCADE_STEP_MS),
    ] {
        let item = vertical(3);
        item.append(&label(name, "gallery-muted"));
        item.append(&label(&format!("{time} ms"), "gallery-caption"));
        row.append(&item);
    }
    tokens.append(&row);
    scroll_page(&page)
}

/// Adds the six styleguide screens to the stack in Paper order.
fn add_all_pages(stack: &gtk4::Stack, state: &Rc<Gallery>) {
    while let Some(child) = stack.first_child() {
        stack.remove(&child);
    }
    stack.add_titled(
        &tokens_page(state.variant.get()),
        Some("foundations"),
        "Foundations",
    );
    stack.add_titled(&theme_page(state), Some("theme"), "Theme");
    stack.add_titled(&controls_page(), Some("controls"), "Controls");
    stack.add_titled(&panels_page(state.variant.get()), Some("panels"), "Panels");
    stack.add_titled(&icons_page(state.variant.get()), Some("icons"), "Icons");
    stack.add_titled(&motion_page(), Some("motion"), "Motion");
}

type NavButton = (&'static str, &'static str, gtk4::Button, gtk4::Image);

fn mark_nav_active(buttons: &[NavButton], variant: Variant, current: &str) {
    for (id, icon, button, image) in buttons {
        let selected = *id == current;
        if selected {
            button.add_css_class("gallery-nav-active");
        } else {
            button.remove_css_class("gallery-nav-active");
        }
        button.update_state(&[gtk4::accessible::State::Selected(Some(selected))]);
        let key = if selected {
            "accent_primary"
        } else {
            "text_muted"
        };
        let paintable = glyph(icon, &token_value(variant, key), 16).paintable();
        image.set_paintable(paintable.as_ref());
    }
}

/// Grouped sidebar mirroring the Paper navigation.
fn build_nav(stack: &gtk4::Stack) -> (gtk4::ScrolledWindow, Vec<NavButton>) {
    let nav = vertical(18);
    nav.add_css_class("gallery-sidebar");
    let mut buttons = Vec::new();
    for (group, pages) in [
        (
            "Reference",
            [
                ("foundations", "Foundations", "layout-grid"),
                ("theme", "Theme", "sun"),
            ],
        ),
        (
            "Components",
            [
                ("controls", "Controls", "settings"),
                ("panels", "Panels", "app-window"),
            ],
        ),
        (
            "Assets & behavior",
            [
                ("icons", "Icons", "asterisk"),
                ("motion", "Motion", "audio-waveform"),
            ],
        ),
    ] {
        let items = vertical(5);
        items.append(&label(group, "gallery-group-label"));
        for (id, title, icon) in pages {
            let button = gtk4::Button::new();
            button.add_css_class("gallery-nav-button");
            button.update_property(&[gtk4::accessible::Property::Label(title)]);
            let row = horizontal(10);
            let image = gtk4::Image::new();
            image.set_size_request(16, 16);
            row.append(&image);
            row.append(&label(title, "gallery-nav-label"));
            button.set_child(Some(&row));
            let stack = stack.downgrade();
            button.connect_clicked(move |_| {
                if let Some(stack) = stack.upgrade() {
                    stack.set_visible_child_name(id);
                }
            });
            items.append(&button);
            buttons.push((id, icon, button, image));
        }
        nav.append(&items);
    }
    let scroll = gtk4::ScrolledWindow::new();
    scroll.set_policy(gtk4::PolicyType::Never, gtk4::PolicyType::Automatic);
    scroll.set_width_request(232);
    scroll.set_vexpand(true);
    scroll.set_child(Some(&nav));
    (scroll, buttons)
}

fn update_variant_button(button: &gtk4::Button, variant: Variant) {
    let (name, next, icon) = match variant {
        Variant::Dark => ("Noir", "Paper", "moon"),
        Variant::Light => ("Paper", "Noir", "sun"),
    };
    let row = horizontal(8);
    row.append(&glyph(icon, &token_value(variant, "text_primary"), 14));
    row.append(&label(name, "gallery-label"));
    button.set_child(Some(&row));
    button.update_property(&[gtk4::accessible::Property::Label(&format!(
        "{name} theme. Switch to {next}"
    ))]);
}

fn build_ui(app: &Application, state: Rc<Gallery>) {
    let window = ApplicationWindow::builder()
        .application(app)
        .title("Noir UI")
        .default_width(1440)
        .default_height(900)
        .build();
    window.set_size_request(960, 640);
    window.add_css_class("gallery-window");

    let header = horizontal(12);
    header.add_css_class("gallery-header");
    let brand = horizontal(8);
    brand.add_css_class("gallery-brand");
    brand.set_valign(gtk4::Align::Center);
    let mark = glyph(
        "orbit",
        &token_value(state.variant.get(), "accent_onPrimary"),
        18,
    );
    mark.set_halign(gtk4::Align::Center);
    brand.append(&mark);
    header.append(&brand);
    header.append(&label("Noir UI", "gallery-preview-title"));
    let separator = gtk4::Separator::new(gtk4::Orientation::Vertical);
    separator.set_size_request(1, 18);
    separator.set_valign(gtk4::Align::Center);
    header.append(&separator);
    header.append(&label("Design system", "gallery-muted"));
    let spacer = horizontal(0);
    spacer.set_hexpand(true);
    header.append(&spacer);
    let variant_button = button("");
    variant_button.set_valign(gtk4::Align::Center);
    update_variant_button(&variant_button, state.variant.get());
    header.append(&variant_button);
    let github = gtk4::LinkButton::with_label("https://github.com/noir-desktop/noir-ui", "GitHub");
    github.set_valign(gtk4::Align::Center);
    github.add_css_class("gallery-muted");
    header.append(&github);

    let panes = horizontal(0);
    panes.set_vexpand(true);
    let stack = gtk4::Stack::new();
    stack.set_hexpand(true);
    stack.set_vexpand(true);
    add_all_pages(&stack, &state);
    let (nav, buttons) = build_nav(&stack);
    mark_nav_active(&buttons, state.variant.get(), "foundations");
    stack.connect_visible_child_name_notify({
        let state = state.clone();
        move |stack| {
            if let Some(current) = stack.visible_child_name() {
                mark_nav_active(&buttons, state.variant.get(), &current);
            }
        }
    });
    panes.append(&nav);
    panes.append(&stack);

    variant_button.connect_clicked({
        let state = state.clone();
        let stack = stack.downgrade();
        move |button| {
            let Some(stack) = stack.upgrade() else {
                return;
            };
            let next = match state.variant.get() {
                Variant::Dark => Variant::Light,
                Variant::Light => Variant::Dark,
            };
            state.variant.set(next);
            update_variant_button(button, next);
            let icon = glyph("orbit", &token_value(next, "accent_onPrimary"), 18);
            mark.set_paintable(icon.paintable().as_ref());
            state.apply_style();
            let current = stack
                .visible_child_name()
                .unwrap_or_else(|| "foundations".into());
            add_all_pages(&stack, &state);
            stack.set_visible_child_name(&current);
        }
    });

    let layout = vertical(0);
    layout.add_css_class("gallery-body");
    layout.append(&header);
    layout.append(&panes);
    window.set_child(Some(&layout));

    state.watch_file();
    if let Some(monitor) = state.monitor.borrow().as_ref() {
        let state = Rc::downgrade(&state);
        monitor.connect_changed(move |_, _, _, _| {
            if let Some(state) = state.upgrade() {
                state.apply_style();
            }
        });
    }
    window.present();
}

fn main() {
    let (css_path, variant) = parse_args();
    let app = Application::builder()
        .application_id("dev.noir.gallery")
        .build();
    app.connect_activate(move |app| {
        let display = gdk::Display::default().expect("no display for the gallery");
        let provider = CssProvider::new();
        gtk4::style_context_add_provider_for_display(
            &display,
            &provider,
            gtk4::STYLE_PROVIDER_PRIORITY_APPLICATION,
        );
        let app_provider = CssProvider::new();
        gtk4::style_context_add_provider_for_display(
            &display,
            &app_provider,
            gtk4::STYLE_PROVIDER_PRIORITY_APPLICATION + 1,
        );
        let state = Rc::new(Gallery {
            css_path: css_path.clone(),
            variant: Cell::new(variant),
            provider,
            app_provider,
            rendered_css: gtk4::TextBuffer::new(None),
            monitor: RefCell::new(None),
        });
        state.apply_style();
        build_ui(app, state);
    });
    let no_args: &[&str] = &[];
    app.run_with_args(no_args);
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn builtin_stylesheet_renders_without_placeholders() {
        let css = stylesheet_text(None, Variant::Dark).expect("built-in template renders");
        assert!(!css.contains("{{"), "unreplaced placeholder in:\n{css}");
        assert!(css.contains("#0B0B0C"));
    }

    #[test]
    fn theme_previews_keep_both_variants_in_the_chrome() {
        let css = chrome_stylesheet(Variant::Light);
        assert!(css.contains(".preview-noir"));
        assert!(css.contains(".preview-paper"));
        assert!(css.contains("#0B0B0C"));
        assert!(css.contains("#FBFAF7"));
        assert!(!css.contains("{{"));
    }

    #[test]
    fn motion_previews_use_speed_and_reduced_motion() {
        assert_eq!(preview_ms(160, 2.0, false), 80);
        assert_eq!(preview_ms(30, 0.5, false), 60);
        assert_eq!(preview_ms(160, 1.0, true), 0);
        assert_eq!(preview_ms(160, 0.0, false), 0);
    }

    #[test]
    fn missing_file_reports_an_error_line() {
        let err = stylesheet_text(Some(Path::new("/no/such/file.css")), Variant::Dark)
            .expect_err("missing file is an error");
        assert!(err.contains("cannot read"), "unexpected error: {err}");
    }

    #[test]
    fn swatch_hex_converts_channels() {
        assert_eq!(swatch_hex("#0B0B0C"), Some("#0B0B0C".to_string()));
        assert_eq!(swatch_hex("11, 11, 12"), Some("#0B0B0C".to_string()));
        assert_eq!(swatch_hex("nope"), None);
    }

    #[test]
    fn swatch_rows_are_sorted_and_named() {
        let rows = swatch_rows(Variant::Dark);
        assert!(!rows.is_empty());
        let keys: Vec<&str> = rows.iter().map(|(key, _)| key.as_str()).collect();
        let mut sorted = keys.clone();
        sorted.sort_unstable();
        assert_eq!(keys, sorted);
        assert!(rows.iter().any(|(key, _)| key == "accent_primary"));
    }
}
