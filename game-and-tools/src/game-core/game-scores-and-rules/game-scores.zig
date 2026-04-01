// game-scores.zig
// saving game scores and reseting etc accordingly exposes struct as well
const std = @import("std");
const engine = @import("engine");

const SimpleEncoder = engine.SimpleEncoder;
const FsHelper = engine.FsHelper;

pub const GameScores = struct {
    tempScore: i32 = 0,
    allocator: std.mem.Allocator = undefined,

    rawData: []u8 = undefined,
    displayData: std.ArrayList([]const u8) = undefined,

    path: []const u8 = "test-tmp/test.txt",

    pub fn init(self: *GameScores, allocator: std.mem.Allocator) void {
        self.allocator = allocator;
        self.displayData = .empty;
    }

    pub fn deinit(self: *GameScores) void {
        self.displayData.deinit();
    }

    // Temp score
    pub fn addTempScore(self: *GameScores, score: i32) void {
        self.tempScore += score;
    }

    pub fn resetTempScore(self: *GameScores) void {
        self.tempScore = 0;
    }

    // Score table
    pub fn appendScore(self: *GameScores, player: []const u8, score: []const u8) !void {
        // try self.rawData.append(self.allocator, player);
        // try self.rawData.append(self.allocator, score);
        try self.displayData.append(self.allocator, player);
        try self.displayData.append(self.allocator, score);
    }

    pub fn clearScores(self: *GameScores) !void {
        self.displayData.clearRetainingCapacity();
        // delete file from disk
    }

    pub fn saveOnDisk(self: *GameScores) !void {
        const encoded: std.ArrayList(u8) = try SimpleEncoder.encodeData(self.displayData.items, self.allocator);
        try FsHelper.saveDataInFile(encoded, self.path);
    }

    pub fn getFromDisk(self: *GameScores) !void {
        const fileData = try FsHelper.readDataFromFile(self.path, self.allocator);
        self.rawData = fileData;
        self.displayData = try SimpleEncoder.decodeData(fileData, self.allocator);
    }
};
