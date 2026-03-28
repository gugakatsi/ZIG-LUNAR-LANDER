// scene-manager.zig
// - registry for scenes
// - currentScene
// - onEnter(), onExit(), update(), render()
// - changeScene()
// - ~sceneAllocator?
const std = @import("std");
const testing = std.testing;

// --- Your code under test ---

pub const SceneVTable = struct {
    init: *const fn (*anyopaque) anyerror!void,
    update: *const fn (*anyopaque, f32) anyerror!void,
    render: *const fn (*anyopaque) anyerror!void,
    renderUI: *const fn (*anyopaque) anyerror!void,
    onCamera: ?*const fn (*anyopaque) anyerror!void = null,
};

pub const Scene = struct {
    ptr: *anyopaque,
    vtable: *const SceneVTable,
};

pub const SceneManager = struct {
    current: ?Scene = null,
    previous: ?Scene = null,

    pub fn changeScene(self: *SceneManager, new_scene: Scene) void {
        self.previous = self.current;
        self.current = new_scene;
    }

    pub fn init(self: *SceneManager) !void {
        if (self.current) |sc|
            try sc.vtable.init(sc.ptr);
    }

    pub fn update(self: *SceneManager, dt: f32) !void {
        if (self.current) |sc|
            try sc.vtable.update(sc.ptr, dt);
    }

    pub fn render(self: *SceneManager) !void {
        if (self.current) |sc|
            try sc.vtable.render(sc.ptr);
    }

    pub fn renderUI(self: *SceneManager) !void {
        if (self.current) |sc|
            try sc.vtable.renderUI(sc.ptr);
    }

    pub fn onCamera(self: *SceneManager) !void {
        if (self.current) |sc| {
            if (sc.vtable.onCamera) |onCam| {
                try onCam(sc.ptr);
            }
        }
    }
};

// ------------------------------------------------------------
// Mock Scene for Testing
// ------------------------------------------------------------

// const MockScene = struct {
//     init_called: bool = false,
//     update_called: bool = false,
//     render_called: bool = false,
//     last_dt: f32 = 0,

//     fn init(ptr: *anyopaque) void {
//         const self: *MockScene = @ptrCast(@alignCast(ptr));
//         self.init_called = true;
//     }

//     fn update(ptr: *anyopaque, dt: f32) void {
//         const self: *MockScene = @ptrCast(@alignCast(ptr));
//         self.update_called = true;
//         self.last_dt = dt;
//     }

//     fn render(ptr: *anyopaque) void {
//         const self: *MockScene = @ptrCast(@alignCast(ptr));
//         self.render_called = true;
//     }

//     const vtable = SceneVTable{
//         .init = init,
//         .update = update,
//         .render = render,
//     };
// };

// // ------------------------------------------------------------
// // Tests
// // ------------------------------------------------------------

// test "changeScene sets current and previous correctly" {
//     var manager = SceneManager{};

//     var scene1 = MockScene{};
//     var scene2 = MockScene{};

//     const s1 = Scene{ .ptr = &scene1, .vtable = &MockScene.vtable };
//     const s2 = Scene{ .ptr = &scene2, .vtable = &MockScene.vtable };

//     manager.changeScene(s1);
//     try testing.expect(manager.current != null);
//     try testing.expect(manager.previous == null);

//     manager.changeScene(s2);
//     try testing.expect(manager.current.?.ptr == @as(*anyopaque, @ptrCast(&scene2)));
//     try testing.expect(manager.previous.?.ptr == @as(*anyopaque, @ptrCast(&scene1)));
// }

// test "init calls scene init" {
//     var manager = SceneManager{};
//     var mock = MockScene{};

//     manager.changeScene(Scene{
//         .ptr = &mock,
//         .vtable = &MockScene.vtable,
//     });

//     manager.init();

//     try testing.expect(mock.init_called);
// }

// test "update calls scene update with dt" {
//     var manager = SceneManager{};
//     var mock = MockScene{};

//     manager.changeScene(Scene{
//         .ptr = &mock,
//         .vtable = &MockScene.vtable,
//     });

//     manager.update(0.16);

//     try testing.expect(mock.update_called);
//     try testing.expectEqual(@as(f32, 0.16), mock.last_dt);
// }

// test "render calls scene render" {
//     var manager = SceneManager{};
//     var mock = MockScene{};

//     manager.changeScene(Scene{
//         .ptr = &mock,
//         .vtable = &MockScene.vtable,
//     });

//     manager.render();

//     try testing.expect(mock.render_called);
// }

// test "no crash when current scene is null" {
//     var manager = SceneManager{};

//     // Should not crash
//     manager.init();
//     manager.update(0.1);
//     manager.render();

//     try testing.expect(true);
// }
