const std = @import("std");

test {
    // std.debug.print("DEBUG PRINT", .{});
    _ = @import("./engine/systems/shared-event.zig");
    // _ = @import("./engine/systems/tween.zig");
    _ = @import("./game-core/cosmetic/star-cosmetic.zig");
}

test "physics test" {
    try std.testing.expect(1 == 1);
}
