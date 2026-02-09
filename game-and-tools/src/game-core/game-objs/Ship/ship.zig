// ship.zig
// ship object, exposes ship struct, binds ship-engine, renders related structures of ship (gives render stuff) overall binds ship struct
pub const ShipEngine = struct { 
    x: f32,
    y: f32,
    w: f32,
    y: f32,
    colliderObject: struct {}, // from engine
    shipEngine: struct {},

    displayData: struct {}, // cosmetic, Body, legs, mill for thrust

    pub fn init() {}

    pub fn update(dt: f32) {}

    pub fn render(dt: f32) []RenderData {} 

};