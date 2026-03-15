// scene-floating-menu.zig
// menu scene init(), update(), render()
// 1. inits playing scene's map, animates ship without ui that's all later might pass data to playing as its next in flow
const FloatingMenuScene = struct {
    shipAnimation: FloatingShipAnimation,
    shipUi: ShipUi,
    goToHighScores: InGameIconLabel,
    chooseFuelLabel: ChooseNumberLabel,
    map: MapView,
    stars: StartBackgroundAnimationObj,

    init_called: bool = false,
    update_called: bool = false,
    render_called: bool = false,
    last_dt: f32 = 0,

    fn init(ptr: *anyopaque) void {
        const self: *FloatingMenuScene = @ptrCast(@alignCast(ptr));
        self.init_called = true;
    }

    fn update(ptr: *anyopaque, dt: f32) void {
        const self: *FloatingMenuScene = @ptrCast(@alignCast(ptr));
        self.update_called = true;
        self.last_dt = dt;
    }

    fn render(ptr: *anyopaque) void {
        const self: *FloatingMenuScene = @ptrCast(@alignCast(ptr));
        self.render_called = true;
    }

    const vtable = SceneVTable{
        .init = init,
        .update = update,
        .render = render,
    };
};
