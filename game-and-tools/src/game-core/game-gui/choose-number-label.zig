// choose-number-label.zig
// label with 2 arrows, for choosing number, taking number as ref or pointer it increaseas, listening inputs
const renderer = @import("engine");
const RendererData = renderer.renderer.RendererData;
const RenderCircle = renderer.renderer.RendererText;
const RendererTexture = renderer.renderer.RendererTexture;
const Color = renderer.color.Color;
const Tween = renderer.tween.Tween;

const DimmingLabel = @import("./dimming-label.zig").DimmingLabel;

pub const chooseNumberLabel = struct {
    currentNumber: i32,
    increaseBy: i8 = 100,
    label: struct {},
    leftArrow: struct {},
    rightArrow: struct {},

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RendererData {}
};

// issue #3: Text support in renderer
// issue #4: Icon support in renderer
