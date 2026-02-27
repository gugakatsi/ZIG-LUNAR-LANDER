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

const DimmingLabel = @import("./dimming-label.zig").DimmingLabel;

pub const ShipUi = struct {
    rendererQueue: *RendererQueue,

    x: f32,
    y: f32,
    x1: f32,
    y2: f32,
    score: DimmingLabel = undefined,
    scoreBuffer: [64]u8,
    scoreTotal: i32,

    time: DimmingLabel = undefined,
    timeBuffer: [64]u8,
    timeMs: f32 = 0.0,

    fuel: DimmingLabel = undefined,
    fuelBuffer: [64]u8,
    fuelTotal: f32 = 100.0,

    altitude: DimmingLabel = undefined,
    alt: f32,
    altBuffer: [64]u8,
    hspeed: DimmingLabel = undefined,
    hs: f32,
    hBuffer: [64]u8,
    vspeed: DimmingLabel = undefined,
    vs: f32,
    vBuffer: [64]u8,

    pub fn init(self: *ShipUi) !void {
        // LEFT
        self.score = DimmingLabel{ .animating = false, .x = self.x, .y = self.y, .text = "" };
        self.time = DimmingLabel{ .animating = false, .x = self.x, .y = self.y - 32, .text = "" };
        self.fuel = DimmingLabel{ .animating = false, .x = self.x, .y = self.y - 64, .text = "" };

        // RIGHT
        self.altitude = DimmingLabel{ .animating = false, .x = self.x1, .y = self.y, .text = "" };
        self.hspeed = DimmingLabel{ .animating = false, .x = self.x1, .y = self.y - 32, .text = "" };
        self.vspeed = DimmingLabel{ .animating = false, .x = self.x1, .y = self.y - 64, .text = "" };

        // Assign labels again
        self.refresh();
    }

    // pub fn deinit(self: *ShipUi) void {
    //     self.allocator.free(self.scoreBuffer);
    //     self.allocator.free(self.timeBuffer);
    //     self.allocator.free(self.fuelBuffer);
    //     self.allocator.free(self.altBuffer);
    //     self.allocator.free(self.hBuffer);
    //     self.allocator.free(self.vBuffer);
    // }

    pub fn refresh(self: *ShipUi) void {
        // LEFT
        const scoreText = std.fmt.bufPrint(&self.scoreBuffer, "SCORE: {}", .{self.scoreTotal}) catch return;
        self.score.text = scoreText;
        const timeText = std.fmt.bufPrint(&self.timeBuffer, "TIME: {d:.2}", .{self.timeMs}) catch return;
        self.time.text = timeText;
        const fuelText = std.fmt.bufPrint(&self.fuelBuffer, "FUEL: {d:.1}", .{self.fuelTotal}) catch return;
        self.fuel.text = fuelText;
        // RIGHT
        const altText = std.fmt.bufPrint(&self.altBuffer, "ALT: {d:.1}", .{self.alt}) catch return;
        self.altitude.text = altText;
        const hText = std.fmt.bufPrint(&self.hBuffer, "HSPEED: {d:.1}", .{self.hs}) catch return;
        self.hspeed.text = hText;
        const vText = std.fmt.bufPrint(&self.vBuffer, "VSPEED: {d:.1}", .{self.vs}) catch return;
        self.vspeed.text = vText;
    }

    pub fn update(self: *ShipUi, dt: f32) void {
        // left
        self.score.update(dt);
        self.time.update(dt);
        self.fuel.update(dt);
        // right
        self.altitude.update(dt);
        self.hspeed.update(dt);
        self.vspeed.update(dt);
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
