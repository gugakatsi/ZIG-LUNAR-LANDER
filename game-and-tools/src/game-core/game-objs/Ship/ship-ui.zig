// ship-ui.zig
// displays labels with data from top offset and updates accordingly exposes display ui struct also!
pub const ShipUi = struct {
    score: DimmingLabel,
    time: DimmingLabel,
    fuel: DimmingLabel,

    altitude: DimmingLabel,
    hspeed: DimmingLabel,
    vspeed: DimmingLabel,

    chunks: []u8,

    pub fn animateForTime(time: i32) void {}

    pub fn setAnimation(enabled: bool) void {}

    pub fn init(x: f32, y: f32, w: f32, h: f32) void {} // pointer to Ship (includes engine etc...)

    pub fn update(x: f32, y: f32, dt: f32) void {}

    pub fn render() []RendererData {}

};

// displays and updates current ship data