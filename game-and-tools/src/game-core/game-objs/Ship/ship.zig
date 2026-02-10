// ship.zig
// ship object, exposes ship struct, binds ship-engine, renders related structures of ship (gives render stuff) overall binds ship struct
pub const ShipEngine = struct { 
    x: f32,
    y: f32,
    w: f32,
    h: f32,
    colliderObject: struct {}, // from engine
    shipEngine: struct {},

    displayData: struct {}, // cosmetic, Body, legs, mill for thrust

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render(dt: f32) []RenderData {} 

};