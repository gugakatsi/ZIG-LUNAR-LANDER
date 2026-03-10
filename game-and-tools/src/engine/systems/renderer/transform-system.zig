// TODO postponed
const rl = @import("raylib");

pub const Transform = struct {
    x: i32 = 0,
    y: i32 = 0,
    xv: f32 = 0.0,
    yv: f32 = 0.0,
    rotation: i32 = 0,
    rotationV: f32 = 0.0,
    scale: rl.Vector2 = undefined,
};
