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

pub const EngineDebugMenu = struct {
    rendererQueue: *RendererQueue,

    x: i32,
    y: i32,

    showIds: bool = false,
    showColls: bool = false,
    showCenters: bool = false,
    showRenderBufferS: bool = false,
    showMemUsage: bool = false,

    showIdsLabel: DimmingLabel = undefined,
    idsBuffer: [64:0]u8 = undefined, // <- zero-terminated
    showCentersLabel: DimmingLabel = undefined,
    centersBuffer: [64:0]u8 = undefined,
    showCollShapesLabel: DimmingLabel = undefined,
    collsBuffer: [64:0]u8 = undefined,
    showRenderBufferStats: DimmingLabel = undefined,
    rendersBuffer: [64:0]u8 = undefined,
    showMemoryUsage: DimmingLabel = undefined,
    memBuffer: [64:0]u8 = undefined,

    color: Color = Color{
        .r = 0,
        .g = 255,
        .b = 0,
        .a = 255,
    },

    background: RendererRect = undefined,
    backgroundColor: Color = Color{
        .r = 0,
        .g = 255,
        .b = 0,
        .a = 255,
    },

    pub fn init(self: *EngineDebugMenu) void {
        self.showIdsLabel = DimmingLabel{
            .rendererQueue = self.rendererQueue,
            .animating = false,
            .x = self.x,
            .y = self.y - 16,
            .text = "",
        };
        self.showCentersLabel = DimmingLabel{
            .rendererQueue = self.rendererQueue,
            .animating = false,
            .x = self.x,
            .y = self.y - 32,
            .text = "",
        };
        self.showCollShapesLabel = DimmingLabel{
            .rendererQueue = self.rendererQueue,
            .animating = false,
            .x = self.x,
            .y = self.y - 48,
            .text = "",
        };
        self.showRenderBufferStats = DimmingLabel{
            .rendererQueue = self.rendererQueue,
            .animating = false,
            .x = self.x,
            .y = self.y - 64,
            .text = "",
        };
        self.showMemoryUsage = DimmingLabel{
            .rendererQueue = self.rendererQueue,
            .animating = false,
            .x = self.x,
            .y = self.y - 80,
            .text = "",
        };

        self.background = RendererRect{
            .type = renderer.renderer.RectType.LINE,
            .x = self.x - 32,
            .y = self.y - 100,
            .color = self.backgroundColor.toRl(),
            .w = 300,
            .h = 150,
        };

        self.refresh();
    }

    pub fn refresh(self: *EngineDebugMenu) void {
        const idsText = std.fmt.bufPrintZ(&self.idsBuffer, "SHOW_IDS: {}", .{self.showIds}) catch return;
        const centersText = std.fmt.bufPrintZ(&self.centersBuffer, "SHOW_CENTERS: {}", .{self.showCenters}) catch return;
        const collsText = std.fmt.bufPrintZ(&self.collsBuffer, "SHOW_COLLS: {}", .{self.showColls}) catch return;
        const rendersText = std.fmt.bufPrintZ(&self.rendersBuffer, "SHOW_RSTATS: {}", .{self.showRenderBufferS}) catch return;
        const memText = std.fmt.bufPrintZ(&self.memBuffer, "SHOW_MEM_USG: {}", .{self.showMemUsage}) catch return;

        self.showIdsLabel.text = idsText;
        self.showCentersLabel.text = centersText;
        self.showCollShapesLabel.text = collsText;
        self.showRenderBufferStats.text = rendersText;
        self.showMemoryUsage.text = memText;
    }

    pub fn render(self: *EngineDebugMenu) !void {
        try self.showIdsLabel.render();
        try self.showCentersLabel.render();
        try self.showCollShapesLabel.render();
        try self.showRenderBufferStats.render();
        try self.showMemoryUsage.render();

        const backgroundCmd = RendererCommand{
            .data = RendererData{ .rectangle = self.background },
            .zOrder = 0,
        };
        try self.rendererQueue.push(backgroundCmd);
    }
};
