// star-back-anim.zig
// star-cosmetic spread with noise, given w,h covers it, anims with opt
const startObj = @import("./star-cosmetic.zig");

pub const StartBackgroundAnimationObj = struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,
    animating: bool,
    animatingIndex: i16,

    pub fn animateForTime(time: i32) void {}

    pub fn setAnimation(enabled: bool) void {}

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RendererData {}
};

// issue #1actually more: renderer data as array
