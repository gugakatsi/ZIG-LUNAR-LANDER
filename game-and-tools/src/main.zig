const std = @import("std");
const src = @import("root.zig");

const tools = @import("tools/game-tools.zig");
const GameObjectView = tools.toolGameObjectView.ToolGameObjectView;
// game import
const game = @import("game");

pub fn main() !void {
    // Prints to stderr, ignoring potential errors.
    std.debug.print("All your {s} are belong to us.\n", .{"codebase"});
    try src.bufferedPrint();

    const args = try std.process.argsAlloc(std.heap.page_allocator);
    defer std.process.argsFree(std.heap.page_allocator, args);
    for (args, 0..) |arg, i| {
        std.debug.print("ARGS: {}: {s}\n", .{ i, arg });
    }

    if (args.len < 2) {
        std.debug.print("Usage: app [game|terrain|objectview]\n", .{});
        return;
    }

    try launch(args[1], args);
    // TODO: according args: launch Game or Tool-XYZ
}

pub fn launch(typeArg: []const u8, args: [][:0]u8) !void {
    if (std.mem.eql(u8, typeArg, "game")) {
        try launchGame(args);
    } else if (std.mem.eql(u8, typeArg, "terrain")) {
        try launchTerrainTool();
    } else {
        try launchGameObjectViewTool();
    }
}

pub fn launchGame(args: [][:0]u8) !void {
    var debug: bool = false;
    var debugSceneName: []const u8 = undefined;
    if (args.len >= 3) {
        debug = true;
        debugSceneName = args[2];
    }
    var mainGame = game.mainGame.MainGame{
        .debugScene = debug,
        .debugSceneName = debugSceneName,
    };
    try mainGame.init();
    // try mainGame.gameManager.deinit();
}

pub fn launchTerrainTool() !void {}

pub fn launchGameObjectViewTool() !void {
    var gov = GameObjectView{};
    try gov.init();
    try gov.loop();
}
