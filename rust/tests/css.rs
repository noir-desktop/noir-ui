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
