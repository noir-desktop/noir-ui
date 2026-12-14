//! Icon smoke tests: the shared Lucide set is embedded through `include_str!`,
//! and every committed icon file has a table entry.

use noir_ui::icons;

fn icon_file_count() -> usize {
    let dir = concat!(env!("CARGO_MANIFEST_DIR"), "/../icons");
    std::fs::read_dir(dir)
        .expect("noir-ui icons/ is readable")
        .filter(|entry| {
            entry
                .as_ref()
                .ok()
                .and_then(|e| e.path().extension().map(|x| x == "svg"))
                .unwrap_or(false)
        })
        .count()
}

#[test]
fn known_icon_renders_svg() {
    let moon = icons::svg("moon").expect("noir-ui icon set has moon");
    assert!(
        moon.starts_with("<svg"),
        "moon does not start with <svg"
    );
}

#[test]
fn unknown_icon_is_none() {
    assert!(icons::svg("nope").is_none());
}

#[test]
fn table_covers_every_icon_file() {
    assert_eq!(icons::ICONS.len(), icon_file_count());
}
