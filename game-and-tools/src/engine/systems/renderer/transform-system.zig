// TODO postponed
const rl = @import("raylib");

pub const Transform = struct {
    x: i32,
    y: i32,
    rotation: i32,
    scale: rl.Vector2,
};
