// TODO postponed
const rl = @import("raylib");

pub const Transform = struct {
    x: f32,
    y: f32,
    rotation: f32,
    scale: rl.Vector2,
};
