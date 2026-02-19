// events-list.zig
// enum of possible events in game

// Format sceneName-eventName
pub const shipEvents = enum {
    SHIP_ROTATE_LEFT,
    SHIP_ROTATE_RIGHT,
    SHIP_THRUST,
    SHIP_LAND,
    SHIP_CRASH,
    SHIP_FLOAT,
};

pub const cosmeticEvents = enum {};

pub const terrainEvents = enum {};

pub const gameEventsList = union(enum) { shipEvents: shipEvents, cosmeticEvents: cosmeticEvents, terrainEvents: terrainEvents };

pub fn gameEventToString(ev: gameEventsList) []const u8 {
    return switch (ev) {
        .shipEvents => switch (ev.shipEvents) {
            .SHIP_ROTATE_LEFT => "SHIP_ROTATE_LEFT",
            .SHIP_ROTATE_RIGHT => "SHIP_ROTATE_RIGHT",
            .SHIP_THRUST => "SHIP_THRUST",
            .SHIP_LAND => "SHIP_LAND",
            .SHIP_CRASH => "SHIP_CRASH",
            .SHIP_FLOAT => "SHIP_FLOAT",
        },
        .cosmeticEvents => "COSMETIC_EVENT",
        .terrainEvents => "TERRAIN_EVENT",
    };
}

const std = @import("std");

test "gameEventToString - ship events" {
    const cases = [_]struct {
        input: gameEventsList,
        expected: []const u8,
    }{
        .{ .input = .{ .shipEvents = .SHIP_ROTATE_LEFT }, .expected = "SHIP_ROTATE_LEFT" },
        .{ .input = .{ .shipEvents = .SHIP_ROTATE_RIGHT }, .expected = "SHIP_ROTATE_RIGHT" },
        .{ .input = .{ .shipEvents = .SHIP_THRUST }, .expected = "SHIP_THRUST" },
        .{ .input = .{ .shipEvents = .SHIP_LAND }, .expected = "SHIP_LAND" },
        .{ .input = .{ .shipEvents = .SHIP_CRASH }, .expected = "SHIP_CRASH" },
        .{ .input = .{ .shipEvents = .SHIP_FLOAT }, .expected = "SHIP_FLOAT" },
    };

    for (cases) |case| {
        const result = gameEventToString(case.input);
        try std.testing.expectEqualStrings(case.expected, result);
    }
}

test "gameEventToString - cosmetic event" {
    const result = gameEventToString(.{ .cosmeticEvents = undefined });

    try std.testing.expectEqualStrings("COSMETIC_EVENT", result);
}

test "gameEventToString - terrain event" {
    const result = gameEventToString(.{ .terrainEvents = undefined });

    try std.testing.expectEqualStrings("TERRAIN_EVENT", result);
}
