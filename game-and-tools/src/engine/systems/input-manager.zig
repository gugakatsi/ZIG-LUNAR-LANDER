const std = @import("std");
const rl = @import("raylib");

pub const InputEventType = enum {
    key_down,
    mouse_button_down,
};

pub const InputEvent = struct {
    event_type: InputEventType,
    key: ?rl.KeyboardKey = null,
    mouse_button: ?rl.MouseButton = null,
};

pub const InputManager = struct {
    allocator: std.mem.Allocator = undefined,
    inputQueue: std.ArrayList(InputEvent) = .empty,
    inputRecord: std.ArrayList(InputEvent) = .empty,

    pub fn init(self: *InputManager, alloc: std.mem.Allocator) void {
        self.allocator = alloc;
    }

    pub fn deinit(self: *InputManager) void {
        self.inputQueue.deinit(self.allocator);
        self.inputRecord.deinit(self.allocator);
    }

    pub fn popInputEvent(self: *InputManager) ?InputEvent {
        if (self.inputQueue.items.len == 0)
            return null;

        return self.inputQueue.pop();
    }

    pub fn handleKeyPress(self: *InputManager, key: rl.KeyboardKey) !void {
        if (rl.isKeyPressed(key)) {
            const event = InputEvent{
                .event_type = .key_down,
                .key = key,
            };

            try self.inputQueue.append(self.allocator, event);
            try self.inputRecord.append(self.allocator, event);
        }
    }

    pub fn handleMouse(self: *InputManager, button: rl.MouseButton) !void {
        if (rl.isMouseButtonPressed(button)) {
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
