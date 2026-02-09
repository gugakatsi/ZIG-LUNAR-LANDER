// scene-floating-menu.zig
// menu scene init(), update(), render()
// 1. inits playing scene's map, animates ship without ui that's all later might pass data to playing as its next in flow
pub const SceneFloatingMenu = struct {
    shipAnimation: FloatingShipAnimation,
    shipUi: ShipUi,

    goToHighScores: InGameIconLabel,

    chooseFuelLabel: ChooseNumberLabel,

    map: MapView,
    stars: StartBackgroundAnimationObj,

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RenderData {}
};
