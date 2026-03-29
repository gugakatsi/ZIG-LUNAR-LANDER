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
    x1: i32 = 0,
    y2: i32 = 0,
    marginLeft: i32 = 32,
    marginRight: i32 = 32,

    fontSize: i32 = 22,
    font: ?renderer.resManager.Font,
    score: DimmingLabel = undefined,
    scoreBuffer: [64:0]u8 = undefined,
    scoreTotal: i32 = 0,

    time: DimmingLabel = undefined,
    timeBuffer: [64:0]u8 = undefined,
    timeMs: f32 = 0.0,

    fuel: DimmingLabel = undefined,
    fuelBuffer: [64:0]u8 = undefined,
    fuelTotal: f32 = 100.0,

    altitude: DimmingLabel = undefined,
    alt: f32 = 0.0,
    altBuffer: [64:0]u8 = undefined,
    hspeed: DimmingLabel = undefined,
    hs: f32 = 0.0,
    hBuffer: [64:0]u8 = undefined,
    vspeed: DimmingLabel = undefined,
    vs: f32 = 0.0,
    vBuffer: [64:0]u8 = undefined,

    pub fn init(self: *ShipUi, allocator: std.mem.Allocator) !void {
        self.allocator = allocator;
        // LEFT
        self.score = DimmingLabel{ .rendererQueue = self.rendererQueue, .animating = false, .x = self.x, .y = self.y, .text = "", .font = self.font };
        self.time = DimmingLabel{ .rendererQueue = self.rendererQueue, .animating = false, .x = self.x, .y = self.y - 32, .text = "", .font = self.font };
        self.fuel = DimmingLabel{ .rendererQueue = self.rendererQueue, .animating = false, .x = self.x, .y = self.y - 64, .text = "", .font = self.font };

        // RIGHT
        self.altitude = DimmingLabel{ .rendererQueue = self.rendererQueue, .animating = false, .x = self.x1, .y = self.y, .text = "", .font = self.font };
        self.hspeed = DimmingLabel{ .rendererQueue = self.rendererQueue, .animating = false, .x = self.x1, .y = self.y - 32, .text = "", .font = self.font };
        self.vspeed = DimmingLabel{ .rendererQueue = self.rendererQueue, .animating = false, .x = self.x1, .y = self.y - 64, .text = "", .font = self.font };

        // Assign labels again
        try self.refresh();
        // recalc layout
        self.recalcPositions();
    }

    pub fn recalcPositions(self: *ShipUi) void {
        // Left doesnt need any calc
        self.score.x = self.x + self.marginLeft;
        self.time.x = self.x + self.marginLeft;
        self.fuel.x = self.x + self.marginLeft;
        // Right
        const highestTitleLen = cHelpers.measureTextWidthWithDefaultFont(std.fmt.bufPrintZ(&self.hBuffer, "HSPEED: {}", .{120}) catch return, self.fontSize);
        const rightPos = (self.x1 - highestTitleLen - self.marginRight);
        self.altitude.x = rightPos;
        self.hspeed.x = rightPos;
        self.vspeed.x = rightPos;
    }

    pub fn refresh(self: *ShipUi) !void {
        // LEFT
        self.score.text = std.fmt.bufPrintZ(&self.scoreBuffer, "SCORE: {}", .{self.scoreTotal}) catch return;
        self.time.text = std.fmt.bufPrintZ(&self.timeBuffer, "TIME: {}", .{self.timeMs}) catch return;
        self.fuel.text = std.fmt.bufPrintZ(&self.fuelBuffer, "FUEL: {}", .{self.fuelTotal}) catch return;
        // RIGHT
        self.altitude.text = std.fmt.bufPrintZ(&self.altBuffer, "ALT: {}", .{self.alt}) catch return;
        self.hspeed.text = std.fmt.bufPrintZ(&self.hBuffer, "HSPEED: {}", .{self.hs}) catch return;
        self.vspeed.text = std.fmt.bufPrintZ(&self.vBuffer, "VSPEED: {}", .{self.vs}) catch return;
    }

    pub fn update(self: *ShipUi, dt: f32) !void {
        _ = self;
        _ = dt;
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
