// scene-high-scores.zig
// simple list of highscores with dates with scroll option
// fetches data from filesys, 1 array
pub const SceneHighScores = struct {
    gameScores: GameScores,
    stars: StartBackgroundAnimationObj,
    cache: []u8,

    pub fn init() void {}

    pub fn update(dt: f32) void {}

    pub fn render() []RenderData {}
};

// Fetch gameScores save in cache, display in scroll list
// issue #4: Scrolling and render ??
