// events-list.zig
// enum of possible events in game

// Format sceneName-eventName
pub const gameEventsList = union(enum) { shipEvents, cosmeticEvents, terrainEvents };

pub const shipEvents = enum {};

pub const cosmeticEvents = enum {};

pub const terrainEvents = enum {};
