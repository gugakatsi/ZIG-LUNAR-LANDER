// gui-render.zig
// wrapper around for raylib-gui
const std = @import("std");
const rl = @import("raylib");
const gui = @import("raygui");

const RayInputGuiData = struct {};

const RayLabelGuiData = struct {};

const RayButtonGuiData = struct {};

const InstantGui = union(enum) {
    label: RayLabelGuiData,
    input: RayLabelGuiData,
    button: RayLabelGuiData,
};

pub fn renderInstantGui() void {}

pub fn renderRayInputGui() void {
    // TEXT INPUT
    _ = gui.GuiTextBox(
        rl.Rectangle{ .x = 20, .y = 100, .width = 200, .height = 30 },
        &text_buffer,
        text_buffer.len,
        true, // edit mode
    );
}

pub fn renderRayLabelGui() void {
    gui.GuiLabel(
        rl.Rectangle{ .x = 20, .y = 20, .width = 200, .height = 30 },
        "Hello raygui",
    );
}

pub fn renderRayButtonGui() void {
    _ = gui.button(rl.Rectangle{ .x = position.x + 20 + window_scroll.x, .y = position.y + 50 + window_scroll.y, .width = 100, .height = 25 }, "Button 1");
}

// Icon
//  _ = rg.drawIcon(71, @intFromFloat(position.x + size.x - 20), @intFromFloat(position.y + size.y - 20), 1, rl.Color.gray); ???
