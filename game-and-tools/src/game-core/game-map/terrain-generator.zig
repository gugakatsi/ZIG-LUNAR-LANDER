// terrain-generator.zig
// generates terrain for game with algorithm
pub const Terrain = struct {
    x1: f32,
    y1: f32,
    x2: f32,
    y2: f32,
    w: f32,
    h: f32,
    isPadding: bool,
    bonusPoint: i8,
};

pub fn terrain_generator() []Terrain {}

pub fn make_rand_walk() []Terrain {}

pub fn make_paddings() []Terrain {}
