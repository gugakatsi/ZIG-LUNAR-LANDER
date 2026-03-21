// COSMETIC
pub const CosmeticStar = @import("./cosmetic/star-cosmetic.zig");
pub const CosmeticStarBackground = @import("./cosmetic/stars-background-animation.zig");

// SHIP
pub const ShipEngine = @import("./game-objs/Ship/ship-engine.zig");
pub const Ship = @import("./game-objs/Ship/ship.zig");
pub const FloatingShipAnim = @import("./game-objs/Ship/floating-ship-anim.zig");
pub const CrashingShipAnim = @import("./game-objs/Ship/crashing-ship-anim.zig");

// GAME GUI
pub const ChooseNumberLabel = @import("./game-gui/choose-number-label.zig");
pub const DimmingLabel = @import("./game-gui/dimming-label.zig");
pub const Icons = @import("./game-gui/icons.zig");
pub const InGameIconLabel = @import("./game-gui/ingame-icon-label.zig");
pub const ShipLabel = @import("./game-gui/ingame-icon-label.zig");
pub const ShipUi = @import("./game-gui/ship-ui.zig");

// Debug ui
pub const GameDebugMenu = @import("./game-gui/game-debug-menu.zig");
pub const EngineDebugMenu = @import("./game-gui/engine-debug-menu.zig");

// Game Map
pub const MapView = @import("./game-map/map-view.zig");
pub const TerrainChunk = @import("./game-map/terrain-chunk.zig");
pub const TerrainGenerator = @import("./game-map/terrain-generator.zig");
pub const TerrainView = @import("./game-map/terrain-view.zig");

// Game Replay Looper
pub const GameReplayLooper = @import("./game-replay-looper/replay-loop.zig");

// Game scores
pub const GameRules = @import("./game-scores-and-rules/game-rules.zig");
pub const GameScores = @import("./game-scores-and-rules/game-scores.zig");

// EVENTS
pub const GameEventsList = @import("./events/events-list.zig");
pub const GameEventsProcessor = @import("./events/events-processor.zig");

// Replay
pub const ReplayRecord = @import("./game-replay-looper/replay-loop.zig");
