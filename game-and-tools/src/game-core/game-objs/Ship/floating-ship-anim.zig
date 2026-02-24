// float-ship-anim.zig
// takes ship obj as arg, animates on given x,y floating in some vector dirs
const std = @import("std");

const Ship = @import("../Ship/ship.zig").Ship;

pub const FloatingShipAnimation = struct {
    ship: Ship,

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render(dt: f32) []RenderData {}
};

// 1. Ship
// 2. Give random hSpeed and rotation right
// 3. just update
