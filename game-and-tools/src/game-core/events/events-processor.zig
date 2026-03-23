// Every event processing lives here
const std = @import("std");
const engine = @import("engine");

const FileHelper = engine.FsHelper;

const EngineContext = engine.engineContext.EngineContext;
const SharedEventItem = engine.sharedEvent.SharedEventItem;
const DebugOpts = @import("engine").debugOpts.DebugOptions;
const sceneManager = engine.SceneManager;

const GameEventsList = @import("./events-list.zig");

pub const GameEventsProcessor = struct {
    debugOpts: DebugOpts = undefined,
    debugLog: std.ArrayList([]const u8) = undefined,
    engineCtx: *const EngineContext = undefined,
    allocator: std.mem.Allocator = undefined,

    // Callbacks
    ctx: ?*anyopaque = null,

    // Ship related acllbacks
    onShipCommand: ?*const fn (ctx: *anyopaque, command: []const u8) void = null,

    // Scene related and landing
    onSceneChangeCommand: ?*const fn (ctx: *anyopaque, command: []const u8) void = null,
    onLandingCommand: ?*const fn (ctx: *anyopaque, command: []const u8) void = null,

    pub fn init(engineCtx: *EngineContext, allocator: std.mem.Allocator, debOpts: DebugOpts, sManager: *sceneManager.SceneManager) !GameEventsProcessor {
        return GameEventsProcessor{
            .sceneManager = sManager,
            .debugOpts = debOpts,
            .debugLog = .empty,
            .engineCtx = engineCtx,
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *GameEventsProcessor) void {
        self.debugLog.deinit(self.allocator);
    }

    pub fn processEvents(self: *GameEventsProcessor) !void {
        // process all collected events for this frame
        // var event: ?SharedEventItem = self.engineCtx.*.sharedEvent.popEvent();
        while (self.engineCtx.*.sharedEvent.popEvent()) |event| {
            if (std.mem.startsWith(u8, event.name, "SHIP")) {
                try self.processShipEvent(event);
            }
            if (std.mem.startsWith(u8, event.name, "SCENE")) {
                try self.processSceneEvents(event);
            }
            if (std.mem.startsWith(u8, event.name, "LE")) {
                try self.processShipLandingEvents(event);
            }
            try self.logAction(event);
        }
    }

    pub fn logAction(self: *GameEventsProcessor, event: SharedEventItem) !void {
        try self.debugLog.append(self.allocator, event.name);
    }

    pub fn dismissEvents(self: *GameEventsProcessor) void {
        // dismiss all collected events in some case
        self.engineCtx.*.sharedEvent.clearCurrentEvents();
    }

    // GAME SPECIFIC
    pub fn processShipEvents(self: *GameEventsProcessor, event: SharedEventItem) !void {
        const callback = self.onShipCommand orelse return error.NoShipCallbackEvents;
        const ctx = self.ctx orelse return error.NoShipContextEvents;
        callback(ctx, event.name);
        try self.logAction(event);
    }

    pub fn processSceneEvents(self: *GameEventsProcessor, event: SharedEventItem) !void {
        const callback = self.onSceneChangeCommand orelse return error.NoSceneChangeCallbackEvents;
        const ctx = self.ctx orelse return error.NoSceneChangeContextEvents;
        callback(ctx, event.name);
        try self.logAction(event);
    }

    pub fn processShipLandingEvents(self: *GameEventsProcessor, event: SharedEventItem) !void {
        const callback = self.onLandingCommand orelse return error.NoLandingCommandCallbackEvents;
        const ctx = self.ctx orelse return error.NoLandingCommandContextEvents;
        callback(ctx, event.name);
        try self.logAction(event);
    }

    // DEBUG
    pub fn logToString(self: *GameEventsProcessor) ![]u8 {
        var buffer = std.ArrayList(u8).init(self.allocator);

        for (self.debugLog.items, 0..) |log, i| {
            try buffer.appendSlice(log);

            if (i < self.debugLog.items.len - 1) {
                try buffer.appendSlice("\n");
            }
        }

        return buffer.toOwnedSlice();
    }

    pub fn printLog(self: *GameEventsProcessor) void {
        std.debug.print("\n[GAME EVENTS PROC LOG]\n", .{});
        for (self.debugLog.items) |log| {
            std.debug.print("{s}\n", .{log});
        }
    }

    pub fn onRuntimeCrash(self: *GameEventsProcessor) !void {
        const str = try self.logToString();
        self.printLog();
        try FileHelper.saveDataInFile(str, "/debug-dump/gep-log.txt");
    }
};

const SharedEvent = @import("engine").sharedEvent.SharedEvent;
const AudioRenderer = @import("engine").audioRenderer.AudioRenderer;
const ResManager = @import("engine").resManager.ResManager;

const debugOpts = DebugOpts{ .disableAudio = true };

// Import real SharedEvent
test "processEvents plays correct audio using real SharedEvent" {
    const allocator = std.testing.allocator;

    // ---- Real SharedEvent ----
    var shared: SharedEvent = SharedEvent{};
    var audio: AudioRenderer = AudioRenderer{
        .debug = true,
    };
    var resManager: ResManager = undefined;
    audio.init();
    resManager.init(allocator, debugOpts);
    shared.init(allocator);
    defer audio.deinit();
    defer resManager.deinit();
    defer shared.deinit();

    const dummy_sound_path: []const u8 = "assets/sounds/test.wav";
    const dpath = try allocator.dupeZ(u8, dummy_sound_path);
    defer allocator.free(dpath);

    const sound_key: i32 = 1;
    try resManager.loadSoundFileAs(dpath, sound_key);

    const sound_key1: i32 = 2;
    try resManager.loadSoundFileAs(dpath, sound_key1);

    const sound_key2: i32 = 3;
    try resManager.loadSoundFileAs(dpath, sound_key2);

    try shared.fireEvent(GameEventsList.gameEventToString(GameEventsList.gameEventsList{
        .shipEvents = .SHIP_THRUST,
    }));
    try shared.fireEvent(GameEventsList.gameEventToString(GameEventsList.gameEventsList{
        .shipEvents = .SHIP_CRASH,
    }));
    try shared.fireEvent(GameEventsList.gameEventToString(GameEventsList.gameEventsList{
        .shipEvents = .SHIP_LAND,
    }));

    // std.debug.print("FIRED EVENTS", .{});

    var engine_ctx = EngineContext{
        .sharedEvent = &shared,
        .audio = &audio,
        .resManager = &resManager,
    };

    var processor = try GameEventsProcessor.init(&engine_ctx, allocator, debugOpts);
    defer processor.deinit();

    // ---- Act ----
    try processor.processEvents();

    // ---- Assert ----
    try std.testing.expect(processor.debugLog.items.len == 6);
}

test "dismissEvents clears only current events" {
    const allocator = std.testing.allocator;

    // ---- Real SharedEvent ----
    var shared: SharedEvent = SharedEvent{};
    var audio: AudioRenderer = AudioRenderer{
        .debug = true,
    };
    var resManager: ResManager = undefined;
    audio.init();
    resManager.init(allocator, debugOpts);
    shared.init(allocator);
    defer audio.deinit();
    defer resManager.deinit();
    defer shared.deinit();

    try shared.fireEvent(GameEventsList.gameEventToString(GameEventsList.gameEventsList{
        .shipEvents = .SHIP_THRUST,
    }));
    try shared.fireEvent(GameEventsList.gameEventToString(GameEventsList.gameEventsList{
        .shipEvents = .SHIP_CRASH,
    }));

    var engine_ctx = EngineContext{
        .sharedEvent = &shared,
        .audio = &audio,
        .resManager = &resManager,
    };
    var processor = try GameEventsProcessor.init(&engine_ctx, allocator, debugOpts);
    defer processor.deinit();

    processor.dismissEvents();

    try std.testing.expect(shared.currentEvents.items.len == 0);
    try std.testing.expect(shared.allEvents.items.len == 2);
}
