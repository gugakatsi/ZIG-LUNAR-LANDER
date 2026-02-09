// file-sys.zig
// filesystem helper with decode/encode for high scores

// 1 encode format: `date-playerX | score; ....`
// decode: split with ; then parse
const std = @import("std");

pub fn saveDataInFile(data: []u8, path: []u8) !void {
    const file = std.fs.cwd().openFile(path, .{ .write = true, .append = true, .create = true });
    defer file.close();
    try file.writeAll(data);
}

pub fn readDataFromFile(path: []u8, alloc: std.mem.Allocator) !void {
    return try std.fs.cwd().readFileAlloc(alloc, path, 1 << 20);
}
