use noir_ui::tokens::motion;

#[test]
fn new_motion_tokens_match_spec() {
    assert_eq!(motion::CURVE_OUT, [0.16, 1.0, 0.3, 1.0]);
    assert_eq!(motion::CURVE_IN, [0.7, 0.0, 0.84, 0.0]);
    assert_eq!(motion::CURVE_IN_OUT, [0.65, 0.0, 0.35, 1.0]);
    assert_eq!(motion::OVERSHOOT, 1.4);
    assert_eq!(motion::SPRING_STIFFNESS, 3.0);
    assert_eq!(motion::SPRING_DAMPING, 0.25);
    assert_eq!(motion::SPRING_MASS, 1.0);
    assert_eq!(motion::ENTER_MS, 220);
    assert_eq!(motion::EXIT_MS, 140);
    assert_eq!(motion::HOVER_MS, 120);
}
