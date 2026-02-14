// physics.zig
// Gravity and collision checker for now
const trnsfrm = @import("./renderer/transform-system.zig");

pub const CollPoint = struct {
    x: f32,
    y: f32,
};

pub const Coll_Shape_Points = struct {
    points: []CollPoint,
    w: f32 = 0,
    h: f32 = 0,
};

pub const Coll_Shape_Rectangle = struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,
};

pub const Coll_Shape_Line = struct {
    x1: f32,
    y1: f32,
    x2: f32,
    y2: f32,
    thickness: f32 = 0,
};

pub const Coll_Shape_Circle = struct {
    x: f32,
    y: f32,
    r: f32,
};

pub const Coll_Shape = union(enum) { rectangle: Coll_Shape_Rectangle, points: Coll_Shape_Points, line: Coll_Shape_Line, circle: Coll_Shape_Circle };

pub const SimplePhysics = struct {
    gravityRate: f32 = 0.0,

    pub fn setGravity(self: *SimplePhysics, value: f32) void {
        self.gravityRate = value;
    }

    pub fn pointCollisionChecker(self: *SimplePhysics, col1: Coll_Shape, col2: Coll_Shape, transform: trnsfrm.Transform) void {}

    pub fn aabbCollisionChecker(self: *SimplePhysics, col1: Coll_Shape, col2: Coll_Shape, transform: trnsfrm.Transform) void {}

    pub fn rectVsRect() void {}

    pub fn rectVsPoint() void {}

    //  1. Line as vector AB
    //  2. Project point P on AB
    //  3. Clamp projection on segment
    //  4. measure distance from P to closest point on segmenta
    //  5. Compare with coll radius
    pub fn pointVsLine(self: *SimplePhysics, point: *const Coll_Shape_Points, line: *const Coll_Shape_Line) void {}

    pub fn applyGravity(self: *SimplePhysics, vy: *f32, dt: f32) !void {
        vy.* = self.gravityRate * dt;
    }
};
