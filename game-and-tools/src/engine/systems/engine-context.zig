// engine-context.zig
// Allocators, audio and renderer pointers/refs

const std = @import("std");

pub const Allocators = struct {
    gpa: std.mem.Allocator,
    level_arena: std.heap.ArenaAllocator,
    frame_arena: std.heap.ArenaAllocator,
};

const EngineContext = struct {
    allocators: Allocators,
    window: usize,
    renderer: usize,
    audio: usize,
    debugOpts: usize,
    // current game state

    pub fn init() void {}
};
