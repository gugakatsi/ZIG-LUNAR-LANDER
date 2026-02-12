const std = @import("std");
const rl = @import("raylib");

pub const MouseInputKey = enum { right, left, middle };

pub const InputManager = struct {
    inputQueue: std.ArrayList(u8) = .empty,
    inputRecord: std.ArrayList(u8) = .empty,

    pub fn init(self: *InputManager, alloc: std.mem.Allocator) void {
        // self.inputQueue =
    }

    pub fn deinit(self: *InputManager) void {
        self.inputQueue.deinit();
    }

    pub fn handleKeyPress(self: *InputManager, key: rl.KeyboardKey) void {
        if (rl.isKeyDown(key)) {
            self.inputQueue.append(key);
            self.inputRecord.append(key);
        }
    }

    pub fn handleMouse(self: *InputManager, key: []const u8) void {
        if (rl.isMouseButtonPressed(key)) {
            self.inputQueue.append("M" ++ key);
            self.inputRecord.append("M" ++ key);
        }
    }
};
