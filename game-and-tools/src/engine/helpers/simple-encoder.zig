const std = @import("std");
const ArrayList = std.ArrayList;

pub fn encodeData(
    data: []const []const u8,
    allocator: std.mem.Allocator,
) !std.ArrayList(u8) {
    var out: std.ArrayList(u8) = .empty;

    var i: usize = 0;
    while (i + 1 < data.len) : (i += 2) {
        try out.appendSlice(allocator, data[i]);
        try out.appendSlice(allocator, " | ");
        try out.appendSlice(allocator, data[i + 1]);
        try out.append(allocator, '\n');
    }

    return out;
}

pub fn decodeData(
    data: []const u8,
    allocator: std.mem.Allocator,
) !std.ArrayList([]u8) {
    var result: std.ArrayList([]u8) = .empty;

    var lines = std.mem.splitScalar(u8, data, '\n');
    while (lines.next()) |line| {
        if (line.len == 0) continue;

        var parts = std.mem.splitScalar(u8, line, '|');
        while (parts.next()) |part| {
            const trimmed = std.mem.trim(u8, part, " ");

            const buf = try allocator.alloc(u8, trimmed.len);
            @memcpy(buf, trimmed);

            try result.append(allocator, buf);
        }
    }

    return result;
}

pub fn freeDecodedData(decodedData: *std.ArrayList([]u8), allocator: std.mem.Allocator) !void {
    for (decodedData.items) |item| {
        allocator.free(item);
    }
    decodedData.deinit(allocator);
}

test "encodeData encodes pairs correctly" {
    const alloc = std.testing.allocator;

    const input = [_][]const u8{ "p1", "100", "p2", "200" };
    var encoded = try encodeData(&input, alloc);
    defer encoded.deinit(alloc);

    const expected = "p1 | 100\np2 | 200\n";
    try std.testing.expectEqualStrings(encoded.items, expected);
}

test "encodeData ignores last element if odd number" {
    const alloc = std.testing.allocator;

    const input = [_][]const u8{ "p1", "100", "p2" };
    var encoded = try encodeData(&input, alloc);
    defer encoded.deinit(alloc);

    try std.testing.expectEqualStrings(encoded.items, "p1 | 100\n");
}

test "decodeData splits encoded string back into array" {
    const alloc = std.testing.allocator;

    const encoded = "p1 | 100\np2 | 200\n";
    var decoded = try decodeData(encoded, alloc);
    defer {
        for (decoded.items) |item| alloc.free(item);
        decoded.deinit(alloc);
    }

    try std.testing.expectEqualStrings(decoded.items[0], "p1");
    try std.testing.expectEqualStrings(decoded.items[1], "100");
    try std.testing.expectEqualStrings(decoded.items[2], "p2");
    try std.testing.expectEqualStrings(decoded.items[3], "200");
}

test "empty input produces empty string" {
    const alloc = std.testing.allocator;

    const input = [_][]const u8{};
    var encoded = try encodeData(&input, alloc);
    defer encoded.deinit(alloc);

    try std.testing.expectEqualStrings(encoded.items, "");
}
