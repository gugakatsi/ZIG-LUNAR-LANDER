const rl = @import("raylib");

pub const MathHelper = struct {
    pub fn clamp(value: f32, from: f32, to: f32) f32 {
        return rl.math.clamp(value, from, to);
    }
};
