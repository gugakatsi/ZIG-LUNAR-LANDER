// physics.zig
// Gravity and collision checker for now
const trnsfrm = @import("./renderer/transform-system.zig");

pub const Coll_Shape_Rectangle = struct {};

pub const Coll_Shape_Line = struct {};

pub const Coll_Shape_Circle = struct {};

pub const Coll_Shape = union(enum) {
    rectangle: Coll_Shape_Rectangle,
};

pub const SimplePhysics = struct {
    gravityRate: f32 = 0.0,

    pub fn setGravity(self: *SimplePhysics, value: f32) void {
        self.gravityRate = value;
    }

    pub fn pointCollisionChecker(self: *SimplePhysics, col1: Coll_Shape, col12: Coll_Shape, transform: trnsfrm.Transform) void {}

    pub fn aabbCollisionChecker(self: *SimplePhysics, col1: Coll_Shape, col12: Coll_Shape, transform: trnsfrm.Transform) void {}

    pub fn applyGravity(self: *SimplePhysics, vy: *f32, dt: f32) !void {
        vy.* = self.gravityRate * dt;
    }
};
