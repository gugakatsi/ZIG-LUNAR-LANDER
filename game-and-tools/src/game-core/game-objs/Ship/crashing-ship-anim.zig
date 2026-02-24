// crash-ship-anim.zig
// spawns and animates ship animation from given position with vector direction and time
const std = @import("std");

const Ship = @import("../Ship/ship.zig").Ship;

pub const CrashShipAnim = struct {
    x: f32,
    y: f32,

    pub fn init(x: f32, y: f32) void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RenderData {}
};

// From x,y, collisionVector -> animate crashing of ship
// 1. Given last ship Dir and x,y
// 2. Do random angle oopposite vectors of dir and x,y
// 3. Give high acceleration/speed
// 4.
