const std = @import("std");
const fsHelper = @import("./file-sys.zig");
const encoder = @import("./simple-encoder.zig");

test "integration: encode, save, read, decode works" {
    const alloc = std.testing.allocator;
    // 1️⃣ Prepare test data
    const input = [_][]const u8{ "player1", "100", "player2", "200" };

    // 2️⃣ Encode
    var encoded_list = try encoder.encodeData(&input, alloc);
    defer encoded_list.deinit(alloc);

    // Convert ArrayList(u8) → []u8 for writing
    const encoded_slice = encoded_list.items;

    // 3️⃣ Create temporary file
    try fsHelper.makeDirIfNotExists("test-tmp");
    const temp_file_path = "test-tmp/test.txt";
    defer std.fs.cwd().deleteFile(temp_file_path) catch {};

    // 4️⃣ Save encoded data
    try fsHelper.saveDataInFile(encoded_slice, temp_file_path);

    // 5️⃣ Read back from file
    const read_bytes = try std.fs.cwd().readFileAlloc(alloc, temp_file_path, 1024);
    defer alloc.free(read_bytes);

    // 6️⃣ Decode
    var decoded_list = try encoder.decodeData(read_bytes, alloc);

    // 7️⃣ Verify data
    try std.testing.expectEqualStrings(decoded_list.items[0], "player1");
    try std.testing.expectEqualStrings(decoded_list.items[1], "100");
    try std.testing.expectEqualStrings(decoded_list.items[2], "player2");
    try std.testing.expectEqualStrings(decoded_list.items[3], "200");

    try encoder.freeDecodedData(&decoded_list, alloc);
}
