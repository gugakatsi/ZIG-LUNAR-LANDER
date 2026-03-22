const std = @import("std");
const rl = @import("raylib");

pub const InputEventType = enum {
    key_down,
    mouse_button_down,
};

pub const InputEvent = struct {
    event_type: InputEventType,
    key: rl.KeyboardKey = undefined,
    mouse_button: rl.MouseButton = undefined,
};

// TODO FIX TYPES for KEYBOARD !!!
pub const InputBackend = struct {
    isKeyDown: *const fn (key: rl.KeyboardKey) bool,
    isKeyPressed: *const fn (key: rl.KeyboardKey) bool,
    isMouseButtonPressed: *const fn (button: rl.MouseButton) bool,
};

pub const RaylibBackend = InputBackend{
    .isKeyDown = rl.isKeyDown,
    .isKeyPressed = rl.isKeyPressed,
    .isMouseButtonPressed = rl.isMouseButtonPressed,
};

pub const RayKey = struct {
    // getKey(key: i32) {
    //     return rl.KeyboardKey.
    // }
    pub fn getKeyUp() rl.KeyboardKey {
        return rl.KeyboardKey.up;
    }

    pub fn getKeyDown() rl.KeyboardKey {
        return rl.KeyboardKey.down;
    }

    pub fn getKeyRight() rl.KeyboardKey {
        return rl.KeyboardKey.right;
    }

    pub fn getKeyLeft() rl.KeyboardKey {
        return rl.KeyboardKey.left;
    }

    pub fn getKeySpace() rl.KeyboardKey {
        return rl.KeyboardKey.space;
    }

    pub fn getKeyEnter() rl.KeyboardKey {
        return rl.KeyboardKey.enter;
    }

    pub fn getKeyEscape() rl.KeyboardKey {
        return rl.KeyboardKey.escape;
    }

    pub fn getKeyTab() rl.KeyboardKey {
        return rl.KeyboardKey.tab;
    }
};

// TODO wrap rayKey
// 1. isKeyDown(key: rl.KeyboardKey) compatiblity with handleKeyPress etc....
pub const InputManager = struct {
    allocator: std.mem.Allocator = undefined,
    backend: InputBackend = undefined,
    inputQueue: std.ArrayList(InputEvent) = .empty,
    inputRecord: std.ArrayList(InputEvent) = .empty,

    pub fn init(self: *InputManager, alloc: std.mem.Allocator, backend: InputBackend) void {
        self.allocator = alloc;
        self.backend = backend;
        self.inputQueue = .empty;
        self.inputRecord = .empty;
    }

    pub fn deinit(self: *InputManager) void {
        self.inputQueue.deinit(self.allocator);
        self.inputRecord.deinit(self.allocator);
    }

    pub fn isKeyDown(self: *InputManager, key: rl.KeyboardKey) bool {
        return self.backend.isKeyDown(key);
    }

    pub fn isKeyPressed(self: *InputManager, key: rl.KeyboardKey) bool {
        return self.backend.isKeyPressed(key);
    }

    pub fn isMouseButtonPressed(self: *InputManager, button: rl.KeyboardKey) bool {
        return self.backend.isMouseButtonPressed(button);
    }

    pub fn popInputEvent(self: *InputManager) ?InputEvent {
        if (self.inputQueue.items.len == 0)
            return null;

        return self.inputQueue.pop();
    }

    pub fn handleKeyPress(self: *InputManager, key: rl.KeyboardKey) !void {
        if (self.backend.isKeyPressed(key)) {
            const event = InputEvent{
                .event_type = .key_down,
                .key = key,
            };

            try self.inputQueue.append(self.allocator, event);
            try self.inputRecord.append(self.allocator, event);
        }
    }

    pub fn handleMouse(self: *InputManager, button: rl.MouseButton) !void {
        if (self.backend.isMouseButtonPressed(button)) {
            const event = InputEvent{
                .event_type = .mouse_button_down,
                .mouse_button = button,
            };

            try self.inputQueue.append(self.allocator, event);
            try self.inputRecord.append(self.allocator, event);
        }
    }

    pub fn clearFrame(self: *InputManager) void {
        self.inputQueue.clearRetainingCapacity();
    }
};

// TESTING
// const MockBackend = struct {
//     pub var key_pressed: bool = false;
//     pub var mouse_pressed: bool = false;

//     pub fn isKeyPressed(_: i32) bool {
//         return key_pressed;
//     }

//     pub fn isMouseButtonPressed(_: i32) bool {
//         return mouse_pressed;
//     }
// };

// const mock_backend = InputBackend{
//     .isKeyPressed = MockBackend.isKeyPressed,
//     .isMouseButtonPressed = MockBackend.isMouseButtonPressed,
// };

// test "handleKeyPress pushes event" {
//     var manager: InputManager = undefined;

//     manager.init(std.testing.allocator, mock_backend);
//     defer manager.deinit();

//     MockBackend.key_pressed = true;

//     try manager.handleKeyPress(32);

//     const event = manager.popInputEvent().?;

//     try std.testing.expect(event.event_type == .key_down);
//     try std.testing.expect(event.key == 32);
// }

// test "handleKeyPress no press no event" {
//     var manager: InputManager = undefined;

//     manager.init(std.testing.allocator, mock_backend);
//     defer manager.deinit();

//     MockBackend.key_pressed = false;

//     try manager.handleKeyPress(32);

//     try std.testing.expect(manager.popInputEvent() == null);
// }

// test "handleMouse pushes event" {
//     var manager: InputManager = undefined;

//     manager.init(std.testing.allocator, mock_backend);
//     defer manager.deinit();

//     MockBackend.mouse_pressed = true;

//     try manager.handleMouse(1);

//     const event = manager.popInputEvent().?;

//     try std.testing.expect(event.event_type == .mouse_button_down);
//     try std.testing.expect(event.mouse_button == 1);
// }

// test "clearFrame clears only queue" {
//     var manager: InputManager = undefined;

//     manager.init(std.testing.allocator, mock_backend);
//     defer manager.deinit();

//     MockBackend.key_pressed = true;

//     try manager.handleKeyPress(32);

//     manager.clearFrame();

//     try std.testing.expect(manager.inputQueue.items.len == 0);
//     try std.testing.expect(manager.inputRecord.items.len == 1);
// }
