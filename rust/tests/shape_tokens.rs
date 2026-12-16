use noir_ui::tokens::shape;

#[test]
fn shape_tokens_match_spec_and_bounds() {
    assert_eq!(shape::RADIUS_FRAME, 26);
    assert_eq!(shape::RADIUS_CARD, 16);
    assert_eq!(shape::RADIUS_PILL, 9999);
    assert_eq!(shape::FRAME_BORDER, 8);
    assert_eq!(shape::FRAME_BORDER_MAX, 24);
    assert_eq!(shape::FRAME_RADIUS_MAX, 40);
    assert!(shape::RADIUS_FRAME <= shape::FRAME_RADIUS_MAX);
    assert!(shape::FRAME_BORDER <= shape::FRAME_BORDER_MAX);
}
