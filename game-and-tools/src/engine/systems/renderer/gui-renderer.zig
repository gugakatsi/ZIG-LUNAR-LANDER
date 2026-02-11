// gui-render.zig
// wrapper around for raylib-gui
const std = @import("std");
const rl = @import("raylib");
const gui = @import("raygui");

// Missing: !!! UiEventQueue to handle button clicks
const RayInputGuiData = struct {
    rectangle: struct {
        x: f32,
        y: f32,
        w: f32,
        h: f32,
    },
    textBuffer: []u8,
    editMode: bool = true,
};

const RayLabelGuiData = struct {
    rectangle: struct {
        x: f32,
        y: f32,
        w: f32,
        h: f32,
    },
    text: []const u8,
};

const RayButtonGuiData = struct {
    rectangle: struct {
        x: f32,
        y: f32,
        w: f32,
        h: f32,
    },
    text: []const u8,
};

const InstantGui = union(enum) {
    label: RayLabelGuiData,
    input: RayInputGuiData,
    button: RayButtonGuiData,
};

// Icon
//  _ = rg.drawIcon(71, @intFromFloat(position.x + size.x - 20), @intFromFloat(position.y + size.y - 20), 1, rl.Color.gray); ???

pub const InstantGuiRenderer = struct {
    pub fn renderInstantGui(guiData: *const InstantGui) void {
        switch (guiData.*) {
            .label => |*label| renderRayLabelGui(label),
            .button => |*button| renderRayButtonGui(button),
            .input => |*input| renderRayInputGui(input),
        }
    }

    pub fn renderRayInputGui(inputData: *const RayInputGuiData) void {
        // TEXT INPUT
        _ = gui.textBox(
            rl.Rectangle{ .x = inputData.rectangle.x, .y = inputData.rectangle.y, .width = inputData.rectangle.w, .height = inputData.rectangle.h },
            &inputData.textBuffer,
            inputData.textBuffer.len,
            inputData.editMode, // edit mode
        );
    }

    pub fn renderRayLabelGui(labelData: *const RayLabelGuiData) void {
        gui.label(
            rl.Rectangle{ .x = labelData.rectangle.x, .y = labelData.rectangle.y, .width = labelData.rectangle.w, .height = labelData.rectangle.h },
            labelData.text,
        );
    }

    pub fn renderRayButtonGui(buttonData: *const RayButtonGuiData) void {
        _ = gui.button(rl.Rectangle{ .x = buttonData.rectangle.x, .y = buttonData.rectangle.y, .width = buttonData.rectangle.w, .height = buttonData.rectangle.h }, buttonData.text);
    }
};
