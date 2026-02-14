const rl = @import("raylib");

pub const Color = struct {
    r: u8,
    g: u8,
    b: u8,
    a: u8,

    pub fn toRl(self: Color) void {
        return rl.Color(self.r, self.g, self.b, self.a);
    }
};
