// ship-ui.zig
// displays labels with data from top offset and updates accordingly exposes display ui struct also!
const std = @import("std");

const renderer = @import("engine");
const rendererQueue = renderer.rendererQueue;

const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const Font = renderer.resManager.Font;
const DebugOpts = @import("engine").debugOpts.DebugOptions;

const EngineContext = @import("engine").engineContext.EngineContext;

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

const cHelpers = renderer.cHelpers.CHelpers;

const DimmingLabel = @import("./dimming-label.zig").DimmingLabel;

// TOOD FIX buffer issue in CHelpers
pub const ShipUi = struct {
    rendererQueue: *RendererQueue,
    allocator: std.mem.Allocator = undefined,

    x: i32,
    y: i32,
    x1: i32,
    y2: i32,

    fontSize: i32 = 18,
    score: DimmingLabel = undefined,
    scoreBuffer: [:0]const u8 = undefined,
    scoreTotal: i32 = 0,

    time: DimmingLabel = undefined,
    timeBuffer: [:0]const u8 = undefined,
    timeMs: f32 = 0.0,

    fuel: DimmingLabel = undefined,
    fuelBuffer: [:0]const u8 = undefined,
    fuelTotal: f32 = 100.0,

    altitude: DimmingLabel = undefined,
    alt: f32 = 0.0,
    altBuffer: [:0]const u8 = undefined,
    hspeed: DimmingLabel = undefined,
    hs: f32 = 0.0,
    hBuffer: [:0]const u8 = undefined,
    vspeed: DimmingLabel = undefined,
    vs: f32 = 0.0,
    vBuffer: [:0]const u8 = undefined,

    pub fn init(self: *ShipUi, allocator: std.mem.Allocator) !void {
        self.allocator = allocator;
        // LEFT
        self.score = DimmingLabel{ .rendererQueue = self.rendererQueue, .animating = false, .x = self.x, .y = self.y, .text = "" };
        self.time = DimmingLabel{ .rendererQueue = self.rendererQueue, .animating = false, .x = self.x, .y = self.y - 32, .text = "" };
        self.fuel = DimmingLabel{ .rendererQueue = self.rendererQueue, .animating = false, .x = self.x, .y = self.y - 64, .text = "" };

        // RIGHT
        self.altitude = DimmingLabel{ .rendererQueue = self.rendererQueue, .animating = false, .x = self.x1, .y = self.y, .text = "" };
        self.hspeed = DimmingLabel{ .rendererQueue = self.rendererQueue, .animating = false, .x = self.x1, .y = self.y - 32, .text = "" };
        self.vspeed = DimmingLabel{ .rendererQueue = self.rendererQueue, .animating = false, .x = self.x1, .y = self.y - 64, .text = "" };

        // Assign labels again
        try self.initTitleBuffers();
        try self.refresh();
    }

    // pub fn deinit(self: *ShipUi) void {
    //     self.allocator.free(self.scoreBuffer);
    //     self.allocator.free(self.timeBuffer);
    //     self.allocator.free(self.fuelBuffer);
    //     self.allocator.free(self.altBuffer);
    //     self.allocator.free(self.hBuffer);
    //     self.allocator.free(self.vBuffer);
    // }

    pub fn initTitleBuffers(self: *ShipUi) !void {
        // LEFT
        self.scoreBuffer = try cHelpers.toCString(self.allocator, "SCORE: %d");
        self.timeBuffer = try cHelpers.toCString(self.allocator, "TIME: %.1f");
        self.fuelBuffer = try cHelpers.toCString(self.allocator, "FUEL: %.1f");
        // RIGHT
        self.altBuffer = try cHelpers.toCString(self.allocator, "ALT: %.1f");
        self.hBuffer = try cHelpers.toCString(self.allocator, "HSPEED: %.1f");
        self.vBuffer = try cHelpers.toCString(self.allocator, "VSPEED: %.1f");
    }

    pub fn deinit() void {
        // deinit strings
    }

    pub fn refresh(self: *ShipUi) !void {
        // LEFT
        self.score.text = cHelpers.rlFormatStrInt2("SCORE: %d", self.scoreTotal);
        self.time.text = cHelpers.rlFormatStrDouble(self.timeBuffer, self.timeMs);
        self.fuel.text = cHelpers.rlFormatStrDouble(self.fuelBuffer, self.fuelTotal);
        // RIGHT
        self.altitude.text = cHelpers.rlFormatStrDouble(self.altBuffer, self.alt);
        self.hspeed.text = cHelpers.rlFormatStrDouble(self.hBuffer, self.hs);
        self.vspeed.text = cHelpers.rlFormatStrDouble(self.vBuffer, self.vs);
    }

    pub fn update(self: *ShipUi, dt: f32) !void {
        _ = self;
        _ = dt;
        // left
        // self.score.update(dt);
        // self.time.update(dt);
        // self.fuel.update(dt);
        // // right
        // self.altitude.update(dt);
        // self.hspeed.update(dt);
        // self.vspeed.update(dt);
    }

    pub fn render(self: *ShipUi) !void {
        // LEFT
        try self.score.render();
        try self.time.render();
        try self.fuel.render();
        // RIGHT
        try self.altitude.render();
        try self.hspeed.render();
        try self.vspeed.render();
    }
};
