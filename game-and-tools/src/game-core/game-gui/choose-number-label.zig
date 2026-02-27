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

const EngineContext = @import("engine").engineContext.EngineContext;

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

const InGameIcon = @import("./ingame-icon-label.zig");
const DimmingLabel = @import("./dimming-label.zig");

pub const ChooseNumberLabel = struct {
    rendererQueue: *RendererQueue,

    value: i32,
    dec: i32,
    inc: i32,

    engineCtx: *const EngineContext,

    transform: Transform,
    w: f32,
    h: f32,

    title: []const u8,
    text: DimmingLabel = undefined,
    leftIcon: InGameIcon = undefined,
    rightIcon: InGameIcon = undefined,

    animating: bool,

    pub fn init(self: *ChooseNumberLabel, engineCtx: *const EngineContext) void {
        self.engineCtx = engineCtx;
        self.leftIcon = .{ .transform = Transform{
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
        self.rightIcon = .{ .transform = Transform{
            .x = self.text.x + 16,
            .y = self.transform.y,
        }, .w = self.w - 8, .h = self.h - 8, .color = Color{}, .animating = self.animating };
    }

    pub fn update(self: *ChooseNumberLabel, dt: f32) void {
        _ = dt;
        if (self.engineCtx.inputManager.isKeyPressed(1)) {
            self.value = self.value + self.inc;
        } else if (self.engineCtx.inputManager.isKeyPressed(2)) {
            self.value = self.value + self.dec;
        }
    }

    pub fn render(self: *ChooseNumberLabel) !void {
        const icon = RendererData{
            .texture = self.leftIcon.render(),
        };
        const label = RendererData{ .text = self.text.render() };
        const icon1 = RendererData{
            .texture = self.rightIcon.render(),
        };
        const iconCmd = RendererCommand{ .zOrder = 0, .data = icon };
        const labelCmd = RendererCommand{ .zOrder = 0, .data = label };
        const icon1Cmd = RendererCommand{ .zOrder = 0, .data = icon1 };
        try self.rendererQueue.push(iconCmd);
        try self.rendererQueue.push(labelCmd);
        try self.rendererQueue.push(icon1Cmd);
    }
};
