// scene-crashed.zig
// init(), update(), render()
// 1. takes data from scene-playing scene copies it or something 2. destroys ship and animates it
pub const SceneShipCrashed = struct {
    shipAnimation: CrashShipAnim,
    shipUi: ShipUi,
    map: MapView,
    stars: StartBackgroundAnimationObj,
    replayLoop: ReplayLoop,

    BooooDimmingLabel: DimmingLabel,

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RenderData {}
};
