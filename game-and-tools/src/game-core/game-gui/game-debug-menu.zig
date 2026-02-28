// FPS: 60
// Entities: 12
// Ship velX: 1.3
// Ship velY: -2.8
// Rotation: 4.2
// Landing state: OKAY
const std = @import("std");

const renderer = @import("engine");
const rendererQueue = renderer.rendererQueue;
const RendererData = renderer.renderer.RendererData;
const RendererText = renderer.renderer.RendererText;
const RendererTexture = renderer.renderer.RendererTexture;
const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const Font = renderer.resManager.Font;
const DebugOpts = @import("engine").debugOpts.DebugOptions;

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

const DimmingLabel = @import("./dimming-label.zig").DimmingLabel;

pub const GameDebugMenu = struct {
    x: f32,
    y: f32,

    fps: f32,
    velX: f32,
    velY: f32,
    rotation: f32,

    fpsLabel: DimmingLabel,
    fpsBuffer: [64]u8,
    velxLabel: DimmingLabel,
    velxBuffer: [64]u8,
    velyLabel: DimmingLabel,
    velyBuffer: [64]u8,
    rotationLabel: DimmingLabel,
    rotationBuffer: [64]u8,

    pub fn init(self: *GameDebugMenu) void {
        self.fpsLabel = DimmingLabel{
            .animating = false,
            .x = self.x,
            .y = self.y - 16,
            .text = "",
        };
        self.velxLabel = DimmingLabel{
            .animating = false,
            .x = self.x,
            .y = self.y - 32,
            .text = "",
        };
        self.velyLabel = DimmingLabel{
            .animating = false,
            .x = self.x,
            .y = self.y - 48,
            .text = "",
        };
        self.rotationLabel = DimmingLabel{
            .animating = false,
            .x = self.x,
            .y = self.y - 64,
            .text = "",
        };

        self.refresh();
    }

    pub fn refresh(self: *GameDebugMenu) void {
        const fpsText = std.fmt.bufPrint(&self.fpsBuffer, "FPS: {}", .{self.fps}) catch return;
        const velxText = std.fmt.bufPrint(&self.velxBuffer, "FPS: {}", .{self.velX}) catch return;
        const velyText = std.fmt.bufPrint(&self.velyBuffer, "FPS: {}", .{self.velY}) catch return;
        const rotationText = std.fmt.bufPrint(&self.rotationBuffer, "FPS: {}", .{self.rotation}) catch return;

        self.fpsLabel.text = fpsText;
        self.velxLabel.text = velxText;
        self.velyLabel.text = velyText;
        self.rotationLabel.text = rotationText;
    }

    pub fn render(self: *GameDebugMenu) !void {
        try self.fpsLabel.render();
        try self.velxLabel.render();
        try self.velyLabel.render();
        try self.rotationLabel.render();
    }
};
