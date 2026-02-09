// ship-engine.zig
// ship engine, velocity, thrust, rotation speed n stuff exposed for updating etc... takes initial x, y -> opts like rotation etc take effect on this!
pub const ShipEngine = struct { 
    maxHSpeed: f32 = 0,
    maxVSpeed: f32 = 0,
    currentVSpeed: f32 = 0,
    currentHSpeed: f32 = 0,
    currentRotationAngle: f32 = 0,
    rotationSpeed: f32 = 0,

    pub fn init() {}

    pub fn update(dt: f32) {}

    pub fn rotate() {}

    pub fn thrust() {}

};