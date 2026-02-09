// choose-number-label.zig
// label with 2 arrows, for choosing number, taking number as ref or pointer it increaseas, listening inputs
pub const chooseNumberLabel = struct {
    currentNumber: i32,
    increaseBy: i8 = 100,
    label: struct {},
    leftArrow: struct {},
    rightArrow: struct {},

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RendererData {}
};

// issue #3: Text support in renderer
// issue #4: Icon support in renderer
