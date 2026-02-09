// ingame-icon-label.zig
// label with image icon on the left
const icons = @import("./icons.zig");

pub const InGameIconLabel = struct {
    text: []u8,
    iconRes: icons.InGameIcons,
    x: f32,
    y: f32,    
    w: f32,
    h: f32,

    icon: RenderIcon {},

    animating: bool,
    animatingIndex: i16,

    pub fn animateForTime(time: i32) {}

    pub fn setAnimation(enabled: bool) {}

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render() RendererData {}

};