//! Token smoke tests: every color constant is `#` plus six hex digits,
//! and the motion values match `tokens/motion.json`.

use noir_ui::tokens::{dark, light, motion};

fn assert_hex(color: &str) {
    assert!(
        color.len() == 7
            && color.starts_with('#')
            && color[1..].chars().all(|c| c.is_ascii_hexdigit()),
        "bad color: {color}"
    );
}

#[test]
fn every_dark_color_is_hash_hex() {
    for color in [
        dark::SURFACE_BASE,
        dark::SURFACE_RAISED,
        dark::SURFACE_ELEVATED,
        dark::SURFACE_BORDER,
        dark::SURFACE_OUTLINE,
        dark::SURFACE_SELECTION,
        dark::SURFACE_SHADOW,
        dark::TEXT_PRIMARY,
        dark::TEXT_MUTED,
        dark::TEXT_FAINT,
        dark::ACCENT_PRIMARY,
        dark::ACCENT_ON_PRIMARY,
        dark::ACCENT_SUCCESS,
        dark::ACCENT_WARNING,
        dark::ACCENT_ERROR,
        dark::ACCENT_INFO,
        dark::ANSI_NORMAL_BLACK,
        dark::ANSI_NORMAL_RED,
        dark::ANSI_NORMAL_GREEN,
        dark::ANSI_NORMAL_YELLOW,
        dark::ANSI_NORMAL_BLUE,
        dark::ANSI_NORMAL_MAGENTA,
        dark::ANSI_NORMAL_CYAN,
        dark::ANSI_NORMAL_WHITE,
        dark::ANSI_BRIGHT_BLACK,
        dark::ANSI_BRIGHT_RED,
        dark::ANSI_BRIGHT_GREEN,
        dark::ANSI_BRIGHT_YELLOW,
        dark::ANSI_BRIGHT_BLUE,
        dark::ANSI_BRIGHT_MAGENTA,
        dark::ANSI_BRIGHT_CYAN,
        dark::ANSI_BRIGHT_WHITE,
    ] {
        assert_hex(color);
    }
}

#[test]
fn every_light_color_is_hash_hex() {
    for color in [
        light::SURFACE_BASE,
        light::SURFACE_RAISED,
        light::SURFACE_ELEVATED,
        light::SURFACE_BORDER,
        light::SURFACE_OUTLINE,
        light::SURFACE_SELECTION,
        light::SURFACE_SHADOW,
        light::TEXT_PRIMARY,
        light::TEXT_MUTED,
        light::TEXT_FAINT,
        light::ACCENT_PRIMARY,
        light::ACCENT_ON_PRIMARY,
        light::ACCENT_SUCCESS,
        light::ACCENT_WARNING,
        light::ACCENT_ERROR,
        light::ACCENT_INFO,
        light::ANSI_NORMAL_BLACK,
        light::ANSI_NORMAL_RED,
        light::ANSI_NORMAL_GREEN,
        light::ANSI_NORMAL_YELLOW,
        light::ANSI_NORMAL_BLUE,
        light::ANSI_NORMAL_MAGENTA,
        light::ANSI_NORMAL_CYAN,
        light::ANSI_NORMAL_WHITE,
        light::ANSI_BRIGHT_BLACK,
        light::ANSI_BRIGHT_RED,
        light::ANSI_BRIGHT_GREEN,
        light::ANSI_BRIGHT_YELLOW,
        light::ANSI_BRIGHT_BLUE,
        light::ANSI_BRIGHT_MAGENTA,
        light::ANSI_BRIGHT_CYAN,
        light::ANSI_BRIGHT_WHITE,
    ] {
        assert_hex(color);
    }
}

#[test]
fn anchors_match_the_palette() {
    assert_eq!(dark::ACCENT_PRIMARY, "#F5A623");
    assert_eq!(dark::SURFACE_BASE, "#0B0B0C");
    assert_eq!(light::ACCENT_PRIMARY, "#865700");
}

#[test]
fn motion_values_match_the_tokens() {
    assert_eq!(motion::RISE_DISTANCE, 8.0);
    assert_eq!(motion::BLEND_MS, 120);
    assert_eq!(motion::POPOVER_ENTER_MS, 160);
    assert_eq!(motion::TAB_SLIDE_MS, 180);
    assert_eq!(motion::FADE_MS, 120);
    assert_eq!(motion::CASCADE_STEP_MS, 30);
    assert_eq!(motion::CURVE, "cubic-bezier(0.16, 1, 0.3, 1)");
}
