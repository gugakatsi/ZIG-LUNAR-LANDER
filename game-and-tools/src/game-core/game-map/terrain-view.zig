// terrain-view.zig
// taks generated terrain data and displays it, given offset, exposes pads n stuff
const terrainGenerator = @import("./terrain-generator.zig");

pub const TerrainView = struct {
    terrain: terrainGenerator.Terrain,
    x: f32,
    y: f32,
    w: f32,
    h: f32,

    pub fn animateForTime(time: i32) {}

    pub fn setAnimation(enabled: bool) {}

    pub fn init(terrain: terrainGenerator.Terrain) void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RendererData {}

};

// displays terrain view according to data (isPad , positions )