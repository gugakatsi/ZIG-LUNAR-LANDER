// tool-terrain-view.zig
// simple view for generating and testing terrain data, with some ragui elements to quickly test and refresh
pub const ToolTerrainView = struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,

    terrainData: []Terrain,
    mapView: Mapview,

    regenerateButton: RayButton,

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RendererData {}
};
