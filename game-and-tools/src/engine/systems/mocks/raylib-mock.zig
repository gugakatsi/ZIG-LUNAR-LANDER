pub const Sound = struct {};
pub const Image = struct {};
pub const Font = struct {};

pub fn loadSound(_: []const u8) !Sound {
    return Sound{};
}
pub fn loadImage(_: []const u8) !Image {
    return Image{};
}
pub fn loadFont(_: []const u8) !Font {
    return Font{};
}

pub fn unloadSound(_: Sound) void {}
pub fn unloadImage(_: Image) void {}
pub fn unloadFont(_: Font) void {}
