// map-view.zig
// scroll-view, takes player position and updates given terrain-view accordingly
pub const MapView = struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,

    chunks: []u8,

    pub fn animateForTime(time: i32) {}

    pub fn setAnimation(enabled: bool) {}

    pub fn setChunks(chunks: []u8) {}

    pub fn init(x: f32, y: f32, w: f32, h: f32) void {}

    pub fn update(x: f32, y: f32, dt: f32) void {}

    pub fn render() []RendererData {}

};

// 1. take terrain generator data as input , updateable
// 2. spread in 3 chunks (or X chunks)
// 3. update positions of chunks ( display ) accrdng to given object's x (player)
// 4. Imperative api for settings/adding chunks