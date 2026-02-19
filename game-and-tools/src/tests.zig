const std = @import("std");

test {
    // std.debug.print("DEBUG PRINT", .{});
    // _ = @import("./engine/systems/shared-event.zig");
    // _ = @import("./engine/systems/tween.zig");
    _ = @import("./game-core/cosmetic/star-cosmetic.zig");
    _ = @import("./game-core/cosmetic/stars-background-animation.zig");
    _ = @import("./game-core/events/events-processor.zig");
    _ = @import("./game-core/game-gui/dimming-label.zig");
}

test "physics test" {
    try std.testing.expect(1 == 1);
}
