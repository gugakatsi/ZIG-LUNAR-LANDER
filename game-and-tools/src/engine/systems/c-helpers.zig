const std = @import("std");

pub const CHelpers = struct {
    pub fn toCString(allocator: std.mem.Allocator, str: []const u8) ![:0]const u8 {
        const cStr = try allocator.dupeZ(u8, str);
        return cStr;
    }
};
