// replay-loop.zig
// saves and replays some part of any gameloop scene, do not know how yet!
pub const ReplayMode = enum {
    RECORDING,
    REPLAYING,
};

pub const ReplayLoop = struct {
    mode: ReplayMode,

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RenderData {}
};

// Record shipEvents, position when started, user events with timing
// Replay provides those events artificially thats all
