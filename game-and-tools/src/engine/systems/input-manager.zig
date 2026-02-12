const std = @import("std");
const rl = @import("raylib");

pub const MouseInputKey = enum { right, left, middle };

pub const InputEvent = struct {};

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

    pub fn popInputEvent(self: *InputManager) InputEvent {
        if (self.inputQueue.items.len == 0)
            return null;

        return self.currentEvents.pop();
    }

    pub fn handleKeyPress(self: *InputManager, key: rl.KeyboardKey) void {
        if (rl.isKeyDown(key)) {
            self.inputQueue.append(self.allocator, key);
            self.inputRecord.append(self.allocator, key);
        }
    }

    pub fn handleMouse(self: *InputManager, key: []const u8) void {
        if (rl.isMouseButtonPressed(key)) {
            self.inputQueue.append(self.allocator, "M" ++ key);
            self.inputRecord.append(self.allocator, "M" ++ key);
        }
    }
};
