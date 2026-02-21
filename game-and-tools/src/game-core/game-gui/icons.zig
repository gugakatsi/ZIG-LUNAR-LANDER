const renderer = @import("engine");
const Transform = renderer.transform.Transform;
const RendererData = renderer.renderer.RendererData;
const RendererTexture = renderer.renderer.RendererTexture;
const Color = renderer.color.Color;
const DebugOpts = @import("engine").debugOpts.DebugOptions;
const ResManager = @import("engine").resManager;
const Image = ResManager.Image;

// For res-manager
pub const InGameIconsList = enum(i32) {
    KEYBOARD_TAB_BUTTON,
};

pub const InGameIcon = struct {
    texture: Image,

    transform: Transform,
    w: f32,
    h: f32,
    color: Color,

    pub fn init() void {}

    pub fn update(dt: f32) void {
        _ = dt;
    }

    pub fn render(self: *InGameIcon) RendererTexture {
        return RendererTexture{
            .x = self.transform.x,
            .y = self.transform.y,
            .color = self.color.toRl(),
            .texture = self.texture,
            .rotation = self.transform.rotation,
        };
    }
};
