// ship-ui.zig
// displays labels with data from top offset and updates accordingly exposes display ui struct also!
const std = @import("std");

const renderer = @import("engine");

const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const Font = renderer.resManager.Font;
const DebugOpts = @import("engine").debugOpts.DebugOptions;

const EngineContext = @import("engine").engineContext.EngineContext;

const DimmingLabel = @import("./dimming-label.zig").DimmingLabel;

pub const ShipUi = struct {
    allocator: std.mem.Allocator,

    x: f32,
    y: f32,
    x1: f32,
    y2: f32,
    score: DimmingLabel = undefined,
    scoreLabel: []u8,
    scoreTotal: i32,

    time: DimmingLabel = undefined,
    timeLabel: []u8,
    timeMs: f32 = 0.0,

    fuel: DimmingLabel = undefined,
    fuelLabel: []u8,
    fuelTotal: f32 = 100.0,

    altitude: DimmingLabel = undefined,
    alt: f32,
    altLabel: []u8,
    hspeed: DimmingLabel = undefined,
    hs: f32,
    hLabel: []u8,
    vspeed: DimmingLabel = undefined,
    vs: f32,
    vLabel: []u8,

    pub fn init(self: *ShipUi, allocator: std.mem.Allocator) !void {
        self.allocator = allocator;
        // Get labels first
        try self.getLabels();
        // LEFT
        self.score = DimmingLabel{ .animating = false, .x = self.x, .y = self.y, .text = self.scoreLabel };
        self.time = DimmingLabel{ .animating = false, .x = self.x, .y = self.y - 32, .text = self.timeLabel };
        self.fuel = DimmingLabel{ .animating = false, .x = self.x, .y = self.y - 64, .text = self.fuelLabel };

        // RIGHT
        self.altitude = DimmingLabel{ .animating = false, .x = self.x1, .y = self.y, .text = self.altLabel };
        self.hspeed = DimmingLabel{ .animating = false, .x = self.x1, .y = self.y - 32, .text = self.hLabel };
        self.vspeed = DimmingLabel{ .animating = false, .x = self.x1, .y = self.y - 64, .text = self.vLabel };
    }

    pub fn deinit(self: *ShipUi) void {
        self.allocator.free(self.scoreLabel);
        self.allocator.free(self.timeLabel);
        self.allocator.free(self.fuelLabel);
        self.allocator.free(self.altLabel);
        self.allocator.free(self.hLabel);
        self.allocator.free(self.vLabel);
    }

    pub fn getLabels(self: *ShipUi) !void {
        self.scoreLabel = try std.fmt.allocPrint(self.allocator, "SCORE: {}", .{self.scoreTotal});
        self.timeLabel = try std.fmt.allocPrint(self.allocator, "TIME: {d:.2}", .{self.timeMs});
        self.fuelLabel = try std.fmt.allocPrint(self.allocator, "FUEL: {d:.1}", .{self.fuelTotal});
        self.altLabel = try std.fmt.allocPrint(self.allocator, "ALT: {d:.1}", .{self.alt});
        self.hLabel = try std.fmt.allocPrint(self.allocator, "HSPEED: {d:.1}", .{self.hs});
        self.vLabel = try std.fmt.allocPrint(self.allocator, "VSPEED: {d:.1}", .{self.vs});
    }

    pub fn update(self: *ShipUi, dt: f32) void {
        self.score.update(dt);
        self.time.update(dt);
        self.fuel.update(dt);

        self.altitude.update(dt);
        self.hspeed.update(dt);
        self.fuel.update(dt);
    }

    pub fn render(self: *ShipUi) void {
        // GetLabel cache?

        // LEFT
        self.score.render();
        self.time.render();
        self.fuel.render();
        // RIGHT
        self.altitude.render();
        self.hspeed.render();
        self.fuel.render();
    }
};

// displays and updates current ship data
