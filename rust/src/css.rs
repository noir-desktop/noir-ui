//! Stylesheet renderer: fills `{{name}}` placeholders from the token tables.
//!
//! `extras` (the app's own values and user overrides) replace first, then the
//! token placeholders of the variant. A placeholder with no value stays as
//! written. Values come from constants or from values the app validated.

use crate::css_tokens::{DARK, LIGHT};

/// Token variant the template renders with.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Variant {
    Dark,
    Light,
}

/// Token table of a variant: placeholder names to values, with `_rgb` entries.
pub fn tokens(variant: Variant) -> &'static [(&'static str, &'static str)] {
    match variant {
        Variant::Dark => DARK,
        Variant::Light => LIGHT,
    }
}

/// Fills every `{{key}}` of `extras`, then every token placeholder.
pub fn render(template: &str, variant: Variant, extras: &[(&str, &str)]) -> String {
    let mut out = String::from(template);
    for (key, value) in extras {
        out = out.replace(&format!("{{{{{key}}}}}"), value);
    }
    let table = match variant {
        Variant::Dark => DARK,
        Variant::Light => LIGHT,
    };
    for (key, value) in table {
        out = out.replace(&format!("{{{{{key}}}}}"), value);
    }
    out
}
