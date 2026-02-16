// game-scores.zig
// saving game scores and reseting etc accordingly exposes struct as well
pub const GameScores = struct {
    rawData: []u8,
    displayData: []u8,

    pub fn init() void {}

    pub fn appendScore() !void {}

    pub fn clearScores() !void {}

    pub fn saveOnDisk() void {}

    pub fn getFromDisk() void {}
};
