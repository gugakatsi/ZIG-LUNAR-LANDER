const renderer = @import("engine");
const rendererQueue = renderer.rendererQueue;
const Transform = renderer.transform.Transform;
const RendererData = renderer.renderer.RendererData;
const RendererTexture = renderer.renderer.RendererTexture;
const Color = renderer.color.Color;
const DebugOpts = @import("engine").debugOpts.DebugOptions;
const ResManager = @import("engine").resManager;
const Image = ResManager.Image;

const RendererQueue = rendererQueue.RendererQueue;
const RendererCommand = rendererQueue.RenderCommand;

// For res-manager
pub const InGameIconsList = enum(i32) {
    KEYBOARD_TAB_BUTTON,
};

pub const InGameIcon = struct {
    rendererQueue: *RendererQueue,

    texture: Image,

    transform: Transform,
    w: f32,
    h: f32,
    color: Color,

    pub fn init() void {}

    pub fn update(dt: f32) void {
        _ = dt;
    }

    pub fn render(self: *InGameIcon) !void {
        const texture = RendererTexture{
            .x = self.transform.x,
            .y = self.transform.y,
            .color = self.color.toRl(),
            .texture = self.texture,
            .rotation = self.transform.rotation,
        };
        const cmd = RendererCommand{ .zOrder = 0, .data = texture };
        try self.rendererQueue.push(cmd);
    }
};
