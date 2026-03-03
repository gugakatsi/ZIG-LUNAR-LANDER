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
pub const InGameIconsList = enum(i32) { KEYBOARD_TAB_BUTTON = 0, UP_ARROW_BUTTON = 1, DOWN_ARROW_BUTTON = 2 };

pub const InGameIcon = struct {
    rendererQueue: *RendererQueue,

    texture: ResManager.Texture,

    transform: Transform,
    w: i32,
    h: i32,
    color: Color,

    pub fn init() void {}

    pub fn update(self: *InGameIcon, dt: f32) !void {
        _ = self;
        _ = dt;
    }

    pub fn render(self: *InGameIcon) !void {
        const texture = RendererTexture{
            .x = self.transform.x,
            .y = self.transform.y,
            .color = self.color.toRl(),
            .texture = self.texture.textureObj,
            .rotation = self.transform.rotation,
        };
        const cmd = RendererCommand{ .zOrder = 0, .data = RendererData{
            .texture = texture,
        } };
        try self.rendererQueue.push(cmd);
    }
};
