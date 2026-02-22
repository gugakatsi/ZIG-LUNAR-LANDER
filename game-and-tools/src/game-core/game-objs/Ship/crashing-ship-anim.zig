// crash-ship-anim.zig
// spawns and animates ship animation from given position with vector direction and time
pub const CrashShipAnim = struct {
    x: f32,
    y: f32,
    collisionDir: i32, // vector
    shipBody: struct {},
    shipLegs: struct {},
    shipThrustPart: struct {},

    pub fn init(x: f32, y: f32) void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RenderData {}
};

// From x,y, collisionVector -> animate crashing of ship
