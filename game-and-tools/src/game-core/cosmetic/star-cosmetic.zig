// star-cosmetic.zig
// - single star object with dimming dependant on option
pub const starCosmeticObj = struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,
    animating: bool,
    animatingIndex: i16,

    pub fn animateForTime(time: i32) {}

    pub fn setAnimation(enabled: bool) {}

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render() RendererData {}
};

// Issue #0: importing from engine thing, maybe export as lib after test?
