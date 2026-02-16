// game-loop.zig
// Game loop with delta-time -> with extra frame-by-frame support

// 1. Delta time by window frame
// 2. prev-dt
// 3. other time helpers?
pub const GameLoop = struct {
    dt: f32,
};

//
