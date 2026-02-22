// float-ship-anim.zig
// takes ship obj as arg, animates on given x,y floating in some vector dirs
const ship = @import("../Ship/ship.zig");

pub const FloatingShipAnimation = struct {
    ship: ship.Ship,

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render(dt: f32) []RenderData {}
};

// just animate ship floating in some vector dirs
