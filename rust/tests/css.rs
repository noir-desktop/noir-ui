//! Stylesheet renderer tests: token placeholders, extras and fallthrough.

use noir_ui::css::{render, Variant};

#[test]
fn dark_surface_base_renders_hex() {
    assert_eq!(
        render("{{surface_base}}", Variant::Dark, &[]),
        "#0B0B0C"
    );
}

#[test]
fn dark_surface_base_rgb_renders_channels() {
    assert_eq!(
        render("{{surface_base_rgb}}", Variant::Dark, &[]),
        "11, 11, 12"
    );
}

#[test]
fn light_variant_renders_different_values() {
    assert_ne!(
        render("{{surface_base}}", Variant::Light, &[]),
        render("{{surface_base}}", Variant::Dark, &[])
    );
}

#[test]
fn extras_replace_their_key() {
    assert_eq!(
        render("{{background}}", Variant::Dark, &[("background", "#112233")]),
        "#112233"
    );
}

#[test]
fn extras_win_over_a_token_with_the_same_key() {
    assert_eq!(
        render(
            "{{surface_base}}",
            Variant::Dark,
            &[("surface_base", "#112233")]
        ),
        "#112233"
    );
}

#[test]
fn unknown_placeholder_stays_unchanged() {
    assert_eq!(
        render("{{nope}}", Variant::Dark, &[]),
        "{{nope}}"
    );
}

#[test]
fn tokens_returns_the_dark_table() {
    use noir_ui::tokens;
    let table = noir_ui::css::tokens(Variant::Dark);
    let accent = table
        .iter()
        .find(|(key, _)| *key == "accent_primary")
        .map(|(_, value)| *value)
        .expect("dark table holds accent_primary");
    assert_eq!(accent, tokens::dark::ACCENT_PRIMARY);
}

#[test]
fn tokens_light_table_differs_from_dark() {
    let dark = noir_ui::css::tokens(Variant::Dark);
    let light = noir_ui::css::tokens(Variant::Light);
    assert_ne!(dark, light);
}

#[test]
fn shape_placeholders_render_in_both_variants() {
    let template = "{{radius_frame}} {{radius_card}} {{radius_pill}} {{frame_border}}";
    assert_eq!(render(template, Variant::Dark, &[]), "26px 16px 9999px 8px");
    assert_eq!(render(template, Variant::Light, &[]), "26px 16px 9999px 8px");
    assert_eq!(
        render("{{radius_frame}}", Variant::Dark, &[("radius_frame", "12px")]),
        "12px"
    );
    assert_eq!(
        render("{{frame_border_max}}", Variant::Dark, &[]),
        "{{frame_border_max}}"
    );
}

#[test]
fn primitives_hold_button_chip_and_entry_selectors() {
    let css = noir_ui::css::primitives(Variant::Dark);
    for selector in [
        ".noir-button",
        ".noir-button.selected",
        ".noir-button.primary",
        ".noir-chip",
        ".noir-entry",
        ".noir-entry:focus",
    ] {
        assert!(css.contains(selector), "missing {selector}");
    }
    assert!(!css.contains("{{"), "unrendered placeholder left");
}

#[test]
fn primitives_entry_focus_ring_and_borderless_button() {
    let css = noir_ui::css::primitives(Variant::Dark);
    assert!(
        css.contains("outline: 2px solid #F5A623"),
        "focus ring must use the dark accent"
    );
    assert!(
        css.contains("rgba(245, 166, 35, 0.18)"),
        "selected fill must use the dark accent rgb"
    );
    let first_rule = &css[..css.find('}').expect("first rule closes")];
    assert!(
        first_rule.contains(".noir-button")
            && first_rule.contains(".noir-chip")
            && first_rule.contains("border: none"),
        "button rests without a border"
    );
}

#[test]
fn primitives_light_comes_from_the_light_tokens() {
    let css = noir_ui::css::primitives(Variant::Light);
    assert!(!css.contains("{{"), "unrendered placeholder left");
    assert!(css.contains("#865700"), "light accent renders");
    assert!(!css.contains("#F5A623"), "no dark accent leaks into light");
}
