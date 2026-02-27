// ingame-icon-label.zig
// label with image icon on the left
const renderer = @import("engine");
const rendererQueue = renderer.rendererQueue;
const Transform = renderer.transform.Transform;
const RendererData = renderer.renderer.RendererData;
const RendererText = renderer.renderer.RendererText;
const RendererTexture = renderer.renderer.RendererTexture;

const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const Font = renderer.resManager.Font;
const DebugOpts = @import("engine").debugOpts.DebugOptions;

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

const InGameIcon = @import("./ingame-icon-label.zig");
const DimmingLabel = @import("./dimming-label.zig");

pub const InGameIconLabel = struct {
    rendererQueue: *RendererQueue,

    transform: Transform,
    w: f32,
    h: f32,

    title: []const u8,
    text: DimmingLabel = undefined,
    icon: InGameIcon = undefined,

    animating: bool,

    pub fn init(self: *InGameIconLabel) void {
        self.icon = .{ .transform = Transform{
            .x = self.transform.x,
            .y = self.transform.y,
        }, .w = self.w - 8, .h = self.h - 8, .color = Color{}, .animating = self.animating };
        self.text = DimmingLabel{
            .text = self.title,
            .fontSize = 12.0,
            .x = self.transform.x + 16,
            .y = self.transform.y,
            .w = 50,
            .h = 15,
            .animating = self.animating,
            .debug = false,
        };
    }

    pub fn update(dt: f32) void {
        _ = dt;
    }

    pub fn render(self: *InGameIconLabel) !void {
        const icon = RendererData{
            .texture = self.icon.render(),
        };
        const label = RendererData{ .text = self.text.render() };
        const iconCmd = RendererCommand{
            .zOrder = 0,
            .data = icon,
        };
        const labelCmd = RendererCommand{ .zOrder = 0, .data = label };
        try self.rendererQueue.push(iconCmd);
        try self.rendererQueue.push(labelCmd);
    }
};
