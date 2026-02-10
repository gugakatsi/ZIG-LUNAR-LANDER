// scene-landed.zig
// after playing animates label etc for landing success , takes copy of data from playing
pub const SceneShipLanded = struct {
    ship: Ship,
    shipUi: ShipUi,
    map: MapView,
    stars: StartBackgroundAnimationObj,
    replayLoop: ReplayLoop,

    CongratsDimmingLabel: DimmingLabel,

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RenderData {}
};

// Scene: 1. replaying Ship landing in last few secs and saying congratz, only played if its very badass land
