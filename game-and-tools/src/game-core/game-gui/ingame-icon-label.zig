// ingame-icon-label.zig
// label with image icon on the left
const renderer = @import("engine");
const rendererQueue = renderer.rendererQueue;
const Transform = renderer.transform.Transform;
const RendererData = renderer.renderer.RendererData;
const RendererText = renderer.renderer.RendererText;
const RendererTexture = renderer.renderer.RendererTexture;
const ResManager = renderer.resManager;

const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;
const Font = renderer.resManager.Font;
const DebugOpts = @import("engine").debugOpts.DebugOptions;

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

const InGameIcon = @import("./icons.zig").InGameIcon;
const DimmingLabel = @import("./dimming-label.zig").DimmingLabel;

// TODO: add animation to InGameIcon
pub const InGameIconLabel = struct {
    rendererQueue: *RendererQueue,

    transform: Transform,
    w: i32,
    h: i32,

    title: [:0]const u8,
    fontSize: i32 = 12,
    texture: ResManager.Texture,
    iconColor: Color,
    textColor: Color,

    text: DimmingLabel = undefined,
    icon: InGameIcon = undefined,
    animating: bool = false,

    pub fn init(self: *InGameIconLabel) void {
        self.icon = InGameIcon{ .rendererQueue = self.rendererQueue, .transform = Transform{
            .x = self.transform.x,
            .y = self.transform.y,
            .rotation = 0,
            .scale = undefined,
        }, .texture = self.texture, .w = self.w - 8, .h = self.h - 8, .color = self.iconColor };
        self.text = DimmingLabel{
            .rendererQueue = self.rendererQueue,
            .text = self.title,
            // .color = self.textColor,
            .fontSize = self.fontSize,
            .x = self.transform.x + 16 + self.texture.textureObj.width,
            .y = self.transform.y + @divFloor(self.texture.textureObj.height, 3),
            .w = 50,
            .h = 15,
            .animating = self.animating,
            .debug = false,
        };
    }

    pub fn update(self: *InGameIconLabel, dt: f32) !void {
        if (self.animating) {
            self.text.update(dt);
        }
    }

    pub fn render(self: *InGameIconLabel) !void {
        try self.icon.render();
        try self.text.render();
    }
};
