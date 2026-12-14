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
