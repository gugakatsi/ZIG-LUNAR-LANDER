// float-ship-anim.zig
// takes ship obj as arg, animates on given x,y floating in some vector dirs
const std = @import("std");

const Ship = @import("../Ship/ship.zig").Ship;

pub const FloatingShipAnim = struct {
    ship: *Ship,

    pub fn init(self: *FloatingShipAnim, x: f32, y: f32) void {
        self.ship.transform.xv = x;
        self.ship.transform.yv = y;

        self.ship.transform.rotationV = 90.0;
        self.ship.shipEngine.currentRotationAngle = 90.0;
        self.ship.shipEngine.x = x;
        self.ship.shipEngine.y = y;

        self.ship.shipEngine.velX = self.ship.shipEngine.maxHSpeed - 60;
        self.ship.shipEngine.velY = -1; // small upward kick
    }

    pub fn update(self: *FloatingShipAnim, dt: f32) !void {
        try self.ship.update(dt);
    }

    pub fn render(self: *FloatingShipAnim) !void {
        try self.ship.render();
    }
};
// 1. Ship
// 2. Give random hSpeed and rotation right
// 3. just update
