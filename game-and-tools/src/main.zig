const std = @import("std");
const src = @import("root.zig");

const tools = @import("tools/game-tools.zig");
const GameObjectView = tools.toolGameObjectView.ToolGameObjectView;
// game import

pub fn main() !void {
    // Prints to stderr, ignoring potential errors.
    std.debug.print("All your {s} are belong to us.\n", .{"codebase"});
    try src.bufferedPrint();

    const args = try std.process.argsAlloc(std.heap.page_allocator);
    defer std.process.argsFree(std.heap.page_allocator, args);
    for (args, 0..) |arg, i| {
        std.debug.print("ARGS: {}: {s}\n", .{ i, arg });
    }
    try launch(args[1]);
    // TODO: according args: launch Game or Tool-XYZ
}

pub fn launch(typeArg: []const u8) !void {
    if (std.mem.eql(u8, typeArg, "game")) {
        try launchGame();
    } else if (std.mem.eql(u8, typeArg, "terrain")) {
        try launchTerrainTool();
    } else {
        try launchGameObjectViewTool();
    }
}

pub fn launchGame() !void {}

pub fn launchTerrainTool() !void {}

pub fn launchGameObjectViewTool() !void {
    var gov = GameObjectView{};
    try gov.init();
    try gov.loop();
}
