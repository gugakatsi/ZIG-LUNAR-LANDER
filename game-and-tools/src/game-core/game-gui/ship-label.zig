// ship-label.zig
// ship-label label altitude speed etc 2 variants left and right sides (scores) (speed n stuff)
pub const ShipLabel = struct {
    text: []u8,
    x: f32,
    y: f32,    
    w: f32,
    h: f32,

    animating: bool,
    animatingIndex: i16,

    pub fn animateForTime(time: i32) {}

    pub fn setAnimation(enabled: bool) {}

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RendererData {}

};