const std = @import("std");

test {
    // std.debug.print("DEBUG PRINT", .{});
    // _ = @import("./engine/systems/shared-event.zig");
    // _ = @import("./engine/systems/tween.zig");
    // _ = @import("./game-core/cosmetic/star-cosmetic.zig");
    // _ = @import("./game-core/cosmetic/stars-background-animation.zig");
    // _ = @import("./game-core/events/events-processor.zig");
    // _ = @import("./game-core/game-gui/dimming-label.zig");

    // Terrain
    // _ = @import("./game-core/game-map/terrain-generator.zig");
    // _ = @import("./game-core/game-objs/Ship/ship-engine.zig");

    // Scene-states
    _ = @import("./game/scene-states.zig");
}

test "physics test" {
    try std.testing.expect(1 == 1);
}
