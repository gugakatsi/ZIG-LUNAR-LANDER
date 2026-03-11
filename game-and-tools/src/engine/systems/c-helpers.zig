const std = @import("std");
const rl = @import("raylib");

pub const CHelpers = struct {
    pub fn toCString(allocator: std.mem.Allocator, str: []const u8) ![:0]const u8 {
        const cStr = try allocator.dupeZ(u8, str);
        return cStr;
    }

    pub fn toCStackString(buf: *[128:0]u8, text: []const u8) ![:0]const u8 {
        return try std.fmt.bufPrintZ(buf, "{s}", .{text});
    }

    pub fn rlFormatStrInt(number: i32) [:0]const u8 {
        return rl.textFormat("FUEL: %i", .{number});
    }

    pub fn rlFormatStrInt2(textFormat: [:0]const u8, number: i32) [:0]const u8 {
        return rl.textFormat(textFormat, .{number});
    }

    pub fn rlFormatStrDouble(textFormat: [:0]const u8, number: f32) [:0]const u8 {
        return rl.textFormat(textFormat, .{number});
    }

    // TODO consider non-default font
    pub fn measureTextWidthWithDefaultFont(text: [:0]const u8, fontSize: i32) i32 {
        const size = rl.measureText(text, fontSize);
        return size; // width in pixels
    }
};
