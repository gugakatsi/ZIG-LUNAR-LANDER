// star-cosmetic.zig
// - single star object with dimming dependant on option
const renderer = @import("engine");
const RendererData = renderer.renderer.RendererData;

pub const starCosmeticObj = struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,
    animating: bool,
    animatingIndex: i16,

    // pub fn animateForTime(time: f32) void {}

    // pub fn setAnimation(enabled: bool) void {}

    // pub fn init() void {}

    // pub fn update(dt: f32) void {}

    // pub fn render() []RendererData {}
};

// Issue #0: importing from engine thing, maybe export as lib after test?
