// scene-playing.zig
// playing scene, spawns ship and it's ui, and all the game logic here, consider this whole scene data must be copiable to another scene for some purposes
pub const SceneShipPlaying = struct {
    ship: Ship,
    shipUi: ShipUi,
    map: MapView,
    stars: StartBackgroundAnimationObj,
    replayLoop: ReplayLoop,

    landingCheckerLabel: DimmingLabel,

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RenderData {}
};
