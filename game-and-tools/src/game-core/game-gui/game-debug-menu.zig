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
const RendererRect = renderer.renderer.RendererRectangle;
const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const Font = renderer.resManager.Font;
const DebugOpts = @import("engine").debugOpts.DebugOptions;

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

const DimmingLabel = @import("./dimming-label.zig").DimmingLabel;

const CHelper = renderer.cHelpers.CHelpers;

// TODO: diffing for refresh optimization
pub const GameDebugMenu = struct {
    rendererQueue: *RendererQueue,

    x: i32,
    y: i32,

    fps: f32 = 0.0,
    velX: f32 = 0.0,
    velY: f32 = 0.0,
    rotation: f32 = 0.0,

    fpsLabel: DimmingLabel = undefined,
    fpsBuffer: [64:0]u8 = undefined,
    velxLabel: DimmingLabel = undefined,
    velxBuffer: [64:0]u8 = undefined,
    velyLabel: DimmingLabel = undefined,
    velyBuffer: [64:0]u8 = undefined,
    rotationLabel: DimmingLabel = undefined,
    rotationBuffer: [64:0]u8 = undefined,

    background: RendererRect = undefined,
    backgroundColor: Color = Color{
        .r = 255,
        .g = 0,
        .b = 0,
        .a = 255,
    },

    pub fn init(self: *GameDebugMenu) void {
        self.fpsLabel = DimmingLabel{
            .rendererQueue = self.rendererQueue,
            .animating = false,
            .x = self.x,
            .y = self.y - 16,
            .text = "",
        };
        self.velxLabel = DimmingLabel{
            .rendererQueue = self.rendererQueue,
            .animating = false,
            .x = self.x,
            .y = self.y - 32,
            .text = "",
        };
        self.velyLabel = DimmingLabel{
            .rendererQueue = self.rendererQueue,
            .animating = false,
            .x = self.x,
            .y = self.y - 48,
            .text = "",
        };
        self.rotationLabel = DimmingLabel{
            .rendererQueue = self.rendererQueue,
            .animating = false,
            .x = self.x,
            .y = self.y - 64,
            .text = "",
        };

        self.background = RendererRect{
            .type = renderer.renderer.RectType.LINE,
            .x = self.x - 16,
            .y = self.y - 70,
            .color = self.backgroundColor.toRl(),
            .w = 130,
            .h = 100,
        };

        self.refresh();
    }

    pub fn refresh(self: *GameDebugMenu) void {
        const fpsText = std.fmt.bufPrintZ(&self.fpsBuffer, "FPS: {}", .{self.fps}) catch return;
        const velxText = std.fmt.bufPrintZ(&self.velxBuffer, "Ship velX: {}", .{self.velX}) catch return;
        const velyText = std.fmt.bufPrintZ(&self.velyBuffer, "Ship velY: {}", .{self.velY}) catch return;
        const rotationText = std.fmt.bufPrintZ(&self.rotationBuffer, "Rotation: {}", .{self.rotation}) catch return;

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

        const backgroundCmd = RendererCommand{
            .data = RendererData{ .rectangle = self.background },
            .zOrder = 0,
        };
        try self.rendererQueue.push(backgroundCmd);
    }
};
