//! Shared avatar geometry and CSS template helpers for GTK/Rust consumers.

pub const AVATAR_SIZE: i32 = 160;
pub const AVATAR_BORDER_WIDTH: i32 = 2;
pub const AVATAR_FALLBACK_ICON_SIZE: i32 = 80;

/// Renders the `.noir-avatar` and `.noir-avatar-fallback` CSS rules with
/// `{{...}}` design token placeholders for `crate::css::render`.
pub fn avatar_css(inner_size: i32, border_width: i32) -> String {
    format!(
        ".noir-avatar {{\n    min-width: {size}px;\n    min-height: {size}px;\n    border-radius: 9999px;\n    background: {{{{surface_elevated}}}};\n    border: {border}px solid {{{{accent_primary}}}};\n    color: {{{{text_muted}}}};\n}}\n\n.noir-avatar-fallback {{\n    color: {{{{text_muted}}}};\n}}",
        size = inner_size,
        border = border_width,
    )
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::css::{render, Variant};

    #[test]
    fn avatar_css_expands_amber_border_token() {
        let template = avatar_css(AVATAR_SIZE - AVATAR_BORDER_WIDTH, AVATAR_BORDER_WIDTH);
        let rendered = render(&template, Variant::Dark, &[]);
        assert!(rendered.contains("min-width: 158px;"));
        assert!(rendered.contains("border: 2px solid #F5A623;"));
        assert!(rendered.contains(".noir-avatar-fallback"));
    }
}
