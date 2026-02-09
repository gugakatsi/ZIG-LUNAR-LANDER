// physics.zig
// Gravity and collision checker for now
pub const Coll_Shape_Rectangle = struct {};

pub const Coll_Shape = union(enum) {
    rectangle: Coll_Shape_Rectangle,
};

pub const Physics = struct {
    gravityRate: f32 = 0.0,

    pub fn collisionChecker(collShape: Coll_Shape) !void {}

    pub fn applyGravity() !void {}
};
