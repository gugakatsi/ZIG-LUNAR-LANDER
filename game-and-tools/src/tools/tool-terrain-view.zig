// tool-terrain-view.zig
// simple view for generating and testing terrain data, with some ragui elements to quickly test and refresh
const std = @import("std");
const engine = @import("engine");
const game_core = @import("game-core");

pub const ToolTerrainView = struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,

    pub fn init() void {}

    pub fn update(dt: f32) void {
        _ = dt;
    }

    pub fn render() void {}
};
