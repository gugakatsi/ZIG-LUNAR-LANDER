// debug-options.zig
// simple struct holding current debug opts for engine
pub const DebugOptions = struct {
    freezePhysics: bool = false,
    collisionOverlays: bool = false,
    frameByFrameLoop: bool = false,
};
