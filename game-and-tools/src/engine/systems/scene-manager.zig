// scene-manager.zig
// - registry for scenes
// - currentScene
// - onEnter(), onExit(), update(), render()
// - changeScene()
// - ~sceneAllocator?

// VERTY STATE MACHINE DEPENDANT
pub const SceneManager = struct {
    id: i32,
    prevScene: []u8,
    currentScene: []u8,

    // API
    pub fn changeScene(self: *SceneManager, comptime scene: type, obj: *scene) void {
        self.prevScene = self.currentScene;
        self.currentScene = scene;
        self.init(type, obj);
    }

    // CYCLE
    pub fn init(self: *SceneManager, comptime scene: type, obj: *scene) void {
        if (self.currentScene) {
            obj.init();
        }
    }

    pub fn update(self: *SceneManager, comptime scene: type, obj: *scene, dt: f32) void {
        if (self.currentScene) {
            obj.update(dt);
        }
    }

    pub fn render(self: *SceneManager, comptime scene: type, obj: *scene) void {
        if (self.currentScene) {
            obj.render();
        }
    }
};
