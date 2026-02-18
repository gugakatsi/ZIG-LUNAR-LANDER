// events-list.zig
// enum of possible events in game

// Format sceneName-eventName
pub const gameEventsList = union(enum) { shipEvents, cosmeticEvents, terrainEvents };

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
