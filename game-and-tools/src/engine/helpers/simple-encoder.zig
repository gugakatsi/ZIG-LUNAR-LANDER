const std = @import("std");

pub fn encodeData(
    data: [][]const u8,
    allocator: std.mem.Allocator,
) ![]u8 {
    var out = std.ArrayList(u8).init(allocator);
    defer out.deinit();

    var i: usize = 0;
    while (i + 1 < data.len) : (i += 2) {
        try out.appendSlice(data[i]);
        try out.appendSlice(" | ");
        try out.appendSlice(data[i + 1]);
        try out.append('\n');
    }

    return try out.toOwnedSlice();
}

pub fn decodeData(
    data: []const u8,
    allocator: std.mem.Allocator,
) ![][]u8 {
    var result = std.ArrayList(u8).init(allocator);
    defer result.deinit();

    // Split into lines
    var lines = std.mem.splitScalar(u8, data, '\n');
    while (lines.next()) |line| {
        if (line.len == 0) continue; // skip empty lines

        // Split each line by " | "
        const parts = std.mem.splitSlice(u8, line, " | ");
        var iter = parts.iterator();

        while (iter.next()) |part| {
            // Copy part into allocator
            const copy = try allocator.alloc(u8, part.len);
            std.mem.copy(u8, copy, part);
            try result.append(copy);
        }
    }

    return try result.toOwnedSlice();
}

test "encodeData encodes pairs correctly" {
    var allocator = std.testing.allocator;
    const input = [_][]const u8{ "p1", "100", "p2", "200" };
    const encoded = try encodeData(input, allocator);
    defer allocator.free(encoded);

    const expected = "p1 | 100\np2 | 200\n";
    try std.testing.expectEqualStrings(encoded, expected);
}

test "encodeData ignores last element if odd number" {
    var allocator = std.testing.allocator;
    const input = [_][]const u8{ "p1", "100", "p2" };
    const encoded = try encodeData(input, allocator);
    defer allocator.free(encoded);

    const expected = "p1 | 100\n"; // "p2" ignored
    try std.testing.expectEqualStrings(encoded, expected);
}

test "decodeData splits encoded string back into array" {
    var allocator = std.testing.allocator;
    const encoded = "p1 | 100\np2 | 200\n";
    const decoded = try decodeData(encoded, allocator);
    defer for (decoded) |s| allocator.free(s);

    try std.testing.expectEqualStrings(decoded[0], "p1");
    try std.testing.expectEqualStrings(decoded[1], "100");
    try std.testing.expectEqualStrings(decoded[2], "p2");
    try std.testing.expectEqualStrings(decoded[3], "200");
}

// test "round-trip encode -> decode returns original" {
//     var allocator = std.heap.page_allocator;
//     const original = [_][]const u8{ "player1", "42", "player2", "99" };

//     const encoded = try encodeData(original, allocator);
//     defer allocator.free(encoded);

//     const decoded = try decodeData(encoded, allocator);
//     defer for (decoded) |s| allocator.free(s);

//     try std.testing.expectEqual(decoded.len, original.len);
//     for (original) |orig| {
//         try std.testing.expectEqualStrings(orig, decoded[i]);
//     }
// }

test "empty input produces empty string" {
    var allocator = std.testing.allocator;
    const input = [_][]const u8{};
    const encoded = try encodeData(input, allocator);
    defer allocator.free(encoded);

    try std.testing.expectEqualStrings(encoded, "");
}
