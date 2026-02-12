const rl = @import("raylib");

pub const DrawManager = struct {
    pub fn init() void {}

    pub fn beginFrame() void {
        rl.beginDrawing();
    }

    pub fn endFrame() void {
        rl.endDrawing();
    }

    pub fn clearBackground() void {
        rl.clearBackground(.ray_white);
    }
};
